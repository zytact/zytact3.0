#!/usr/bin/env node
import { mkdirSync, writeFileSync } from 'node:fs';
import { dirname } from 'node:path';

const cdpPort = Number(process.env.ZYTACT_CDP_PORT ?? 9349);
const appPort = Number(process.env.ZYTACT_APP_PORT ?? 3199);
const viewport = process.env.ZYTACT_VIEWPORT ?? '1280x800';
const [command, ...args] = process.argv.slice(2);

const usage = `drive.mjs <command>
  open [path]                 navigate to http://localhost:${appPort}<path> and wait for load
  wait <selector> [ms]        wait until a visible element matches
  click <selector>            real mouse click at the element's center
  scroll <selector>           scroll the first matching element into view
  text <selector>             print the element's innerText
  count <selector>            print how many visible elements match
  eval <js expression>        print the JSON result of an expression
  shot <file.png>             screenshot the viewport
  shot-full <file.png>        screenshot the full page
  close                       close the browser

A selector may end in " :: <text>" to match only visible elements with a line of text equal to <text>.
Set ZYTACT_VIEWPORT=390x844 on every command of a mobile run.`;

const http = (path) => fetch(`http://127.0.0.1:${cdpPort}${path}`).then((r) => r.json());

const relayUrl = (url) => url.replace(/127\.0\.0\.1:\d+|localhost:\d+/, `127.0.0.1:${cdpPort}`);

const connect = async (url) => {
    const socket = new WebSocket(relayUrl(url));
    await new Promise((resolve, reject) => {
        socket.addEventListener('open', resolve, { once: true });
        socket.addEventListener('error', reject, { once: true });
    });
    let nextId = 0;
    const pending = new Map();
    const listeners = new Map();
    socket.addEventListener('message', (event) => {
        const message = JSON.parse(event.data);
        if (message.method) {
            for (const fn of listeners.get(message.method) ?? []) fn(message.params);
            return;
        }
        const waiter = pending.get(message.id);
        if (!waiter) return;
        pending.delete(message.id);
        if (message.error) waiter.reject(new Error(message.error.message));
        else waiter.resolve(message.result);
    });
    const send = (method, params = {}) =>
        new Promise((resolve, reject) => {
            const id = ++nextId;
            pending.set(id, { resolve, reject });
            socket.send(JSON.stringify({ id, method, params }));
        });
    const once = (method, ms = 20000) =>
        new Promise((resolve, reject) => {
            const set = listeners.get(method) ?? new Set();
            listeners.set(method, set);
            const timer = setTimeout(() => {
                set.delete(handler);
                reject(new Error(`Timed out waiting for ${method} after ${ms}ms`));
            }, ms);
            timer.unref?.();
            const handler = (params) => {
                clearTimeout(timer);
                set.delete(handler);
                resolve(params);
            };
            set.add(handler);
        });
    return { send, once, close: () => socket.close() };
};

const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

const evaluate = async (cdp, expression) => {
    const { result, exceptionDetails } = await cdp.send('Runtime.evaluate', {
        expression,
        awaitPromise: true,
        returnByValue: true,
    });
    if (exceptionDetails)
        throw new Error(exceptionDetails.exception?.description ?? exceptionDetails.text);
    return result.value;
};

const matches = (selector) => {
    const [css, text] = selector.split(' :: ');
    const textMatch =
        text === undefined
            ? ''
            : ` && e.innerText.split("\\n").some((line) => line.trim() === ${JSON.stringify(text)})`;
    return `[...document.querySelectorAll(${JSON.stringify(css)})].filter((e) => e.getClientRects().length > 0${textMatch})`;
};

const find = (selector) => `${matches(selector)}[0]`;

const centerOf = (selector, forceScroll = false) => `(() => {
    const el = ${find(selector)};
    if (!el) return null;
    let r = el.getBoundingClientRect();
    const inView = r.top >= 0 && r.left >= 0 && r.bottom <= window.innerHeight && r.right <= window.innerWidth;
    if (${forceScroll} || !inView) {
        el.scrollIntoView({ block: 'center', inline: 'center', behavior: 'instant' });
        r = el.getBoundingClientRect();
    }
    return { x: r.x + r.width / 2, y: r.y + r.height / 2 };
})()`;

const waitFor = async (cdp, selector, ms = 10000, forceScroll = false) => {
    const deadline = Date.now() + ms;
    while (Date.now() < deadline) {
        const point = await evaluate(cdp, centerOf(selector, forceScroll));
        if (point) return point;
        await sleep(150);
    }
    throw new Error(`No visible element matches ${selector} after ${ms}ms`);
};

const click = async (cdp, selector) => {
    const { x, y } = await waitFor(cdp, selector);
    for (const type of ['mouseMoved', 'mousePressed', 'mouseReleased']) {
        await cdp.send('Input.dispatchMouseEvent', {
            type,
            x,
            y,
            button: 'left',
            clickCount: 1,
        });
    }
};

const captureShot = async (cdp, file, full = false) => {
    const { data } = await cdp.send('Page.captureScreenshot', {
        format: 'png',
        ...(full ? { captureBeyondViewport: true } : {}),
    });
    mkdirSync(dirname(file), { recursive: true });
    writeFileSync(file, Buffer.from(data, 'base64'));
    console.log('saved', file);
};

const run = async () => {
    if (command === 'close') {
        const { webSocketDebuggerUrl } = await http('/json/version');
        const browser = await connect(webSocketDebuggerUrl);
        await browser.send('Browser.close').catch(() => {});
        return;
    }
    const page = (await http('/json/list')).find((target) => target.type === 'page');
    if (!page) throw new Error('No page target. Run doctor.sh.');
    const cdp = await connect(page.webSocketDebuggerUrl);
    const [width, height] = viewport.split('x').map(Number);
    await cdp.send('Emulation.setDeviceMetricsOverride', {
        width,
        height,
        deviceScaleFactor: 1,
        mobile: width < 768,
    });
    try {
        switch (command) {
            case 'open': {
                await cdp.send('Page.enable');
                const loaded = cdp.once('Page.loadEventFired', 20000);
                const nav = await cdp.send('Page.navigate', {
                    url: `http://localhost:${appPort}${args[0] ?? '/'}`,
                });
                if (nav?.errorText) throw new Error(`Navigation failed: ${nav.errorText}`);
                await loaded;
                console.log(await evaluate(cdp, 'location.href'));
                return;
            }
            case 'wait':
                await waitFor(cdp, args[0], Number(args[1] ?? 10000));
                console.log('found', args[0]);
                return;
            case 'click':
                await click(cdp, args[0]);
                await sleep(200);
                console.log('clicked', args[0]);
                return;
            case 'scroll':
                await waitFor(cdp, args[0], 10000, true);
                console.log('scrolled', args[0]);
                return;
            case 'text':
                await waitFor(cdp, args[0]);
                console.log(await evaluate(cdp, `${find(args[0])}.innerText`));
                return;
            case 'count':
                console.log(await evaluate(cdp, `${matches(args[0])}.length`));
                return;
            case 'eval':
                console.log(JSON.stringify(await evaluate(cdp, args.join(' ')), null, 2));
                return;
            case 'shot':
                await captureShot(cdp, args[0], false);
                return;
            case 'shot-full':
                await captureShot(cdp, args[0], true);
                return;
            default:
                console.error(usage);
                process.exitCode = 2;
        }
    } finally {
        cdp.close();
    }
};

run().catch((error) => {
    console.error(error.message);
    process.exitCode = 1;
});
