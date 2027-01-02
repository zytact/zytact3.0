export const siteConfig = {
    firstName: 'Arnab',
    lastName: 'Chakraborty',
    name: 'Arnab Chakraborty',
    tagline: 'Learn • Build • Ship • Repeat',
    description:
        'I take ideas from zero and build them into something real. That means frontend, backend, AI integrations, whatever the project needs, start to finish.',
    role: 'Full-Stack Developer & Builder',
    github: 'https://github.com/zytact',
    twitter: 'https://x.com/zytact',
    linkedin: 'https://linkedin.com/in/zytact',
    email: 'that.zytact@gmail.com',
    discord: 'https://discordapp.com/users/629236782705147904',
    resume: '/resume.pdf',
    location: 'Guwahati, India',
    startYear: 2016,
    get yearsOfExperience() {
        return new Date().getFullYear() - this.startYear;
    },
    copyYear: 2027,
    url: 'https://zytact.com',
    avatar: 'https://avatars.githubusercontent.com/u/50040499?v=4',
    get githubHandle() {
        return this.github.split('/').pop()!;
    },
} as const;

export const navLinks = [
    { name: 'Home', href: '/' },
    { name: 'Proof of Work', href: '/proof-of-work' },
    { name: 'About', href: '/about' },
];

export interface Project {
    id: string;
    title: string;
    description: string;
    fullDescription?: string;
    tags: string[];
    year: number;
    link?: string;
    github?: string;
    featured: boolean;
}

export const projects = [
    {
        id: 'system',
        title: 'System',
        description:
            'A private personal progression app that turns real-world activity into an auditable record. External agents connect over MCP to prepare proposals, but only the Player can confirm anything that becomes permanent.',
        fullDescription: `• System records evidence of real-world growth across eleven Domains (Body, Intelligence, Courage, Discipline, Socializing, Career, Perception, Machiavellianism, Finance, Humor, Romance) and derives XP, levels, and reward points from pinned scoring rules rather than from anything a caller sends.
• The core design constraint: an authorized agent's request is indistinguishable from one the person actually asked for, so confirmation lives only in the web surface. Agents propose quests, assessments, titles, and achievements. They can never approve their own work.
• Ships an MCP server so any agent client can act as a connection: quest planning, trials with a pass condition fixed before the attempt, assessment proposals with evidence provenance, and Todoist task linking. Each connection holds one high-entropy token, shown once and stored as a verifier.
• Every mutation carries an Actor and an Initiative, the agent's own account of whether the Player directed it. Initiative is testimony, not authority, so System records it and never behaves differently because of it.
• Built as a pnpm monorepo on Vite Plus: Next.js 16 and React 19 on the front, Convex for reactive data and server functions, Clerk for identity, and a separate scoring-engine package so progression math stays out of the UI.`,
        tags: [
            'Next.js',
            'TypeScript',
            'Convex',
            'Clerk',
            'MCP',
            'Tailwind',
            'Shadcn UI',
            'Zod',
            'Vitest',
        ],
        year: 2026,
        link: 'https://system.zytact.com',
        featured: true,
    },
    {
        id: 'strokeshare',
        title: 'Strokeshare',
        description:
            'A responsive, high-performance web drawing app (Next.js + React + Konva) with infinite canvas, shape/text/image tools, undo/redo, and export to PNG/SVG/JSON (.str).',
        fullDescription: `• Strokeshare is a polished, production-oriented web drawing application that demonstrates building complex interactive experiences in the browser. It uses Next.js and React with TypeScript to deliver a responsive UI and Konva/react-konva for a high-performance, GPU-accelerated canvas. The app supports freehand drawing, shapes (rectangles/circles/arrows), text editing, image import, pan/zoom, and a transformer-based selection UX for moving/resizing objects.
• Core product capabilities include a robust undo/redo history persisted to localStorage, full canvas import/export (PNG, SVG, and a structured project format .str), and an export pipeline that supports optional background rendering and embedded images. The app uses the File System Access API with fallbacks to deliver a seamless save/load experience across browsers.
• Engineering highlights: a centralized Zustand store for deterministic state and history management; careful Konva integration for touch and mouse input; a custom eraser that computes proximity to lines/shapes for accurate erasure; performant serialization to SVG with image defs; and modular UI built from Radix + Tailwind primitives for accessibility and composability. The design balances feature depth with a concise code structure so the app is maintainable and extensible.`,
        tags: ['Next.js', 'TypeScript', 'Tailwind', 'Shadcn UI', 'React Konva', 'Vitest'],
        year: 2025,
        link: 'https://strokeshare.zytact.com',
        github: 'https://github.com/zytact/strokeshare',
        featured: true,
    },
    {
        id: 'inventrack',
        title: 'Inventrack',
        description:
            'An AI-powered, full‑stack inventory management dashboard built with Next.js and TypeScript that gives small retailers real‑time stock visibility, AI demand forecasts, automated expiry & restock handling, and dynamic pricing recommendations.',
        fullDescription: `• A production‑ready inventory web app tailored for small stores: real‑time inventory, purchases, sales, expired‑stock tracking, and category management to keep daily operations accurate and auditable.
• AI‑first features: integrated LLM pipeline (server route to Gemini) that powers AI stock‑level recommendations, product discontinuation suggestions, and AI‑driven dynamic pricing to optimize margins and reduce waste.
• Data model & multi‑tenant safety: Postgres schema implemented with drizzle-orm (users, items, sold_items, purchases, expired_items, sales_reports) to isolate per‑user data and enable safe, server‑side operations.
• Full stack serverless architecture: Next.js App Router route handlers for backend APIs, ready for serverless deployment (designed for Neon Postgres + Vercel).
• UX & dashboards: polished responsive UI built with TailwindCSS + Shadcn UI components, interactive tables and charts (Recharts), and a focused dashboard with AI tools (stock levels, recommendations, dynamic pricing, expiry tracking).
• Client data fetching & state: efficient client/server sync using @tanstack/react-query for caching, loading states, and optimistic updates.
• Authentication & security: sign‑in and session management wired for production using Clerk (pluggable auth provider).
• Reusable component library: modular UI components (tables, forms, sidebar, navbar, charts) and domain hooks for maintainability and rapid iteration.
• Observability & developer ergonomics: TypeScript across the stack, linting, format scripts, and DB tooling (drizzle-kit) to keep schema, migrations, and local dev consistent. `,
        tags: [
            'Next.js',
            'TypeScript',
            'Tailwind',
            'Shadcn UI',
            'TanStack Query',
            'Clerk',
            'Drizzle ORM',
            'PostgreSQL',
            'AI',
        ],
        year: 2025,
        link: 'https://inventrack.zytact.com',
        github: 'https://github.com/zytact/inventrack',
        featured: true,
    },
    {
        id: 'gramgrab',
        title: 'GramGrab',
        description:
            'Chromium and Firefox MV3 extension and CLI for downloading Instagram media and WhatsApp Web Statuses, with the Rings UI, a Watches inbox, second-login support, and in-place rotate, crop, and frame editing.',
        fullDescription: `• Downloads Instagram posts, carousels, reels, stories, highlights, Instants, and profile pictures through your logged-in browser session, plus the WhatsApp Web Status currently on screen, with no backend or third-party service.
• Ships Watches in beta to follow accounts for new Posts, Stories, Instants, or profile pictures on a background alarm. Watched accounts display Story expiry rings that turn urgent under 6 hours, and updates triage in a split-view Watches inbox with a large preview, filter-preserving multi-select, and undoable removals.
• Supports a second Instagram login on Chromium linked from an Incognito window so you can pick which login fetches media or owns a Watch.
• Uses the Rings UI across a 400x600 popup and dedicated workspace tab, with a full-size in-place editor for 90, 180, or 270 degree rotation and crop on images and videos, a video frame scrubber, silent-video export, edit markers on the results grid, and download history with undoable removals.
• Built as a pnpm monorepo on Vite+ with a React and TypeScript popup, strict Effect schemas for Instagram response decoding, and a minimized runner document for media encoding.
• Shares a versioned protocol with the gramgrab CLI and native host, and ships signed self-updating .crx and .xpi GitHub Releases.
• WhatsApp capture stays invocation-scoped via activeTab with no permanent content script and no WhatsApp host permission, releasing captured media on download, on failure, or on popup close.`,
        tags: ['TypeScript', 'React', 'Effect', 'WebExtensions', 'CLI', 'MV3'],
        year: 2026,
        github: 'https://github.com/zytact/GramGrab',
        featured: true,
    },
    {
        id: 'tantalus',
        title: 'Tantalus',
        description:
            'Cross-platform Electron tray app tracking remaining Codex, Claude, and Opencode usage windows, including pooled CLIProxyAPI accounts.',
        fullDescription: `• Runs in the system tray on Linux, macOS, and Windows to show remaining Codex, Claude, and Opencode usage windows across 5-hour, 7-day, and monthly limits.
• Pools direct sign-ins and CLIProxyAPI hub accounts per provider into one average headline figure and tray number, with individual bars for each account.
• Keeps OAuth tokens and API keys inside the Electron main process, locates WSL logins on Windows, and sends only token-free snapshots to the React UI.
• Tracks burn rate per window to flag unusually fast or slow usage, optionally opens idle 5-hour windows, and serves a read-only remote view over LAN or Tailscale.
• Built with Electron, React, TypeScript, and Vite+, shipping Ed25519-signed in-app updates from GitHub Releases for deb, rpm, macOS tarball, and Windows NSIS installs.`,
        tags: ['TypeScript', 'Electron', 'React', 'Vite+'],
        year: 2026,
        github: 'https://github.com/zytact/tantalus',
        featured: false,
    },
    {
        id: 'is-dl',
        title: 'is-dl',
        description:
            'Vite+ monorepo scraping LinkedIn, Wellfound, Y Combinator, and Unstop with Playwright. Ships a Node REST API and CLI, React + TanStack Router web UI, Go Bubble Tea TUI, application and notes tracking, and resume building.',
        fullDescription: `• Scrapes job and internship postings from LinkedIn using Playwright Chromium or an existing CDP browser session, plus Wellfound, Y Combinator, and Unstop, into normalized JSON runs with rule-based AI-agent signal detection.
• Ships three interfaces from one Vite+ monorepo: a Node.js REST API and CLI with SSE live logs and ZIP export, a React + TanStack Router + Tailwind web UI, and a Go Bubble Tea TUI.
• Tracks applications across append-only statuses from applied and screening through interview, offer, rejected, ghosted, and withdrawn, manages per-job YAML and Markdown notes with attachments, and builds tailored LaTeX resumes.
• Installs as a standalone cross-platform CLI with self-updates from GitHub Releases, built-in rate limiting, company blocklists, and saved search profiles.`,
        tags: ['TypeScript', 'Playwright', 'React', 'Go', 'Bubble Tea', 'TanStack Router', 'Vite+'],
        year: 2026,
        github: 'https://github.com/zytact/is-dl',
        featured: false,
    },
    {
        id: 'pertier',
        title: 'pertier',
        description:
            'Static web app comparing what one turn and one FrontierCode 2.0 task of each AI model costs on subscription tiers versus API pricing, updated daily from a scheduled snapshot.',
        fullDescription: `• Compares per-turn and FrontierCode 2.0 per-task costs across AI subscriptions against direct API pricing so you can see which plans subsidize which models and by how much.
• Filters by subscription plan, model, reasoning effort, and optional limit-reset stretching, keeping every active filter in the URL so any view is shareable.
• Runs as a zero-backend static site built with React 19, TypeScript, Tailwind CSS v4, and Vite+. A daily scheduled job refreshes snapshots from the Priors API, validates them with ArkType, and redeploys.`,
        tags: ['React', 'TypeScript', 'Tailwind', 'ArkType', 'Vite+'],
        year: 2026,
        link: 'https://pertier.zytact.com',
        github: 'https://github.com/zytact/pertier',
        featured: false,
    },
    {
        id: 'sift',
        title: 'sift',
        description:
            'TanStack Start app that sorts a Spotify inbox playlist into your other playlists using NVIDIA NIM suggestions with inline playback.',
        fullDescription: `• Reads tracks from your Spotify inbox playlist alongside the songs already in your other playlists, then asks an NVIDIA NIM model to suggest where each new track belongs.
• Includes inline playback via the Spotify Web Playback SDK so you can audition tracks on the sorting board before approving moves and liking songs.
• Built with TanStack Start, TanStack Router, TanStack Query, React 19, TypeScript, ArkType, and Tailwind CSS v4, with a key-free fake mode for local testing.`,
        tags: ['TanStack Start', 'TypeScript', 'Tailwind', 'Spotify API', 'NVIDIA NIM', 'ArkType'],
        year: 2026,
        link: 'https://sift-rust.vercel.app',
        featured: false,
    },
    {
        id: 'compress',
        title: 'Compress',
        description:
            'Browser-based image crop, resize, and compression tool powered by Rust and WebAssembly off the main thread. Crop, target size, format, and quality stay live on one canvas with hold-to-compare and zero server uploads.',
        fullDescription: `• Runs a unified live crop-and-compress canvas where aspect ratios such as 1:1, 4:5, and 16:9, pan and zoom framing, target file size in KB, format, and quality update together in one pass.
• Shows the compressed result right inside the crop box. Hold the compare button or Space to view the original in its place and see what quality traded away.
• Applies EXIF orientation on decode, converts JPEG, PNG, and Apple HEIC or HEIF locally, keeps the smaller of the source or re-encoded pass, and explains when a HEIC-to-JPEG conversion grows in size.
• Runs the Rust and WASM encoder with Lanczos3 resampling and binary search for target file sizes off the main thread and reuses the decoded image across passes.
• Built with TanStack Start, React 19, TypeScript, Tailwind CSS v4, and shadcn/ui, keeping every image on your device with no server uploads.`,
        tags: ['TanStack Start', 'TypeScript', 'Tailwind', 'Rust', 'WASM'],
        year: 2026,
        link: 'https://compress.zytact.com',
        github: 'https://github.com/zytact/compress',
        featured: false,
    },
    {
        id: 'tether',
        title: 'Tether',
        description:
            'Native Rust and Slint tray app for Linux, macOS, and Windows that sends battery threshold alerts with optional sound and tracks battery health over time.',
        fullDescription: `• Rewritten from the earlier Electron version into a single native Rust and Slint process, cutting tray memory from 153 MB to 18 MB and the Linux deb package from 99.5 MB to 10.1 MB.
• Monitors charging and discharging thresholds to send desktop notifications with optional custom sound in MP3, WAV, Ogg Vorbis, FLAC, M4A, or AAC format, configurable alert counts, check intervals, and Linux urgency levels.
• Keeps every setting in a single-instance settings window where changes apply immediately to the running monitor, with open-at-login tray startup.
• Displays battery health percentage and plots a daily battery health chart over time, with a color-coded tray icon that turns green from 80%, amber from 60%, and red below.
• Checks GitHub Releases for updates and installs Ed25519-signed bundles in place for deb, rpm, macOS tarball, or Windows NSIS installs, with release notes, required notices, and automatic relaunch.`,
        tags: ['Rust', 'Slint'],
        year: 2026,
        github: 'https://github.com/zytact/tether',
        featured: false,
    },
    {
        id: 'exiftuner',
        title: 'Exif Tuner',
        description:
            'A privacy-first web app to view, batch-edit, and download EXIF metadata on JPEG images directly in the browser, built with Next.js, TypeScript, Tailwind CSS, and piexifjs.',
        fullDescription: `• Solves the common pain of incorrect or missing EXIF metadata by letting users inspect and update date/time, GPS coordinates, and camera make/model without uploading images to a server.
 • Key features: client-side EXIF read/write, batch processing, image preview carousel, form validation, and one-click downloads that preserve image quality.
 • Frontend-focused implementation: uses FileReader + data-URLs for image handling, piexifjs for EXIF manipulation (lib/modifyExif.ts), and a small utility to trigger downloads (lib/downloadImage.ts).
 • Robust UX: form validation via zod + react-hook-form, organized tabs for Date & Time / GPS / Camera, and a responsive component-based UI built with Tailwind CSS and accessible primitives.
 • Privacy-first architecture: all processing happens entirely in the user’s browser (no server-side uploads or storage), making it safe for sensitive photos and reducing operational complexity. `,
        tags: ['Next.js', 'TypeScript', 'Tailwind', 'Piexif JS', 'Zod'],
        year: 2024,
        link: 'https://exiftuner.zytact.com',
        github: 'https://github.com/zytact/ExifTuner',
        featured: false,
    },
    {
        id: 'jiyu',
        title: 'Jiyu',
        description:
            'A polished Flutter anime-tracker (Android-first) that syncs a locally stored watchlist with Firebase, supports Google sign-in, and presents a fast, dark-themed grid UI for tracking Watching / Completed / Dropped series.',
        fullDescription: `• Problem solved: a lightweight, offline-capable mobile app for anime fans to track progress, quickly update episodes watched, and preserve their library with cloud backups.
• Core features: add anime entries, increment watched episodes, move items to Completed or Dropped, delete entries, view total watch time, and restore/save backups to Firebase Storage.
• Platform & languages: built with Flutter and Dart (single codebase targeting Android; iOS build instructions included).
• Authentication: end-to-end Google Sign-In using Firebase Auth with a StreamBuilder-based auth flow for seamless sign-in/sign-out and conditional routing.
• Local persistence: reliable offline-first storage using sqflite (SQLite) with clear DB models and CRUD helpers for Watching / Completed / Dropped lists.
• Cloud sync & backup: integration with Firebase Storage to upload/download user backups so data survives device changes.
• UI & UX: dark theme, responsive staggered grid layout (flutter_staggered_grid_view), Hero transitions, pull-to-refresh, and thoughtful affordances (increment button, long-press actions, user account drawer).
• Asynchronous & state patterns: uses FutureBuilder, StreamBuilder, async/await and Futures for predictable async flows and UI state updates. `,
        tags: ['Flutter', 'Dart', 'Jikan API', 'Firebase'],
        year: 2020,
        github: 'https://github.com/zytact/Jiyu',
        featured: true,
    },
    {
        id: 'tsukuyomi',
        title: 'Tsukuyomi',
        description:
            'A lightweight, privacy-first browser extension built with React and TypeScript that lets users manually suspend tabs to free memory and speed up their browser.',
        fullDescription: `• Solves browser bloat by letting users suspend inactive tabs on demand, keeping tabs available while drastically reducing their memory footprint.
• Clean, focused UI that lists open tabs with favicons and titles, supports single-click suspension and Shift+click range suspension for bulk cleanup.
• Handles differences between Chrome and Firefox extension APIs so the same codebase works across Chromium browsers and Firefox.
• Works entirely offline with no telemetry or tracking, built for users who care about control and data safety.
• Built with modern web tooling for fast iteration and small bundles: React 19, TypeScript, Vite, Bun-friendly scripts, Tailwind for utility-first styling.`,
        tags: ['TypeScript', 'React'],
        year: 2025,
        github: 'https://github.com/zytact/tsukuyomi',
        featured: false,
    },
] as const satisfies ReadonlyArray<Project>;

export interface TechItem {
    name: string;
    category: 'frontend' | 'backend' | 'devops' | 'tools' | 'database' | 'ai';
}

export const techStack = [
    { name: 'React', category: 'frontend' },
    { name: 'Next.js', category: 'frontend' },
    { name: 'TypeScript', category: 'frontend' },
    { name: 'Tailwind CSS', category: 'frontend' },
    { name: 'Clerk Auth', category: 'frontend' },
    { name: 'Better Auth', category: 'frontend' },
    { name: 'Tanstack Query', category: 'frontend' },
    { name: 'Zustand', category: 'frontend' },
    { name: 'Zod', category: 'frontend' },
    { name: 'Node.js', category: 'backend' },
    { name: 'Python', category: 'backend' },
    { name: 'Express', category: 'backend' },
    { name: 'tRPC', category: 'backend' },
    { name: 'Convex', category: 'backend' },
    { name: 'Drizzle ORM', category: 'backend' },
    { name: 'PostgreSQL', category: 'database' },
    { name: 'MongoDB', category: 'database' },
    { name: 'GitHub Actions', category: 'devops' },
    { name: 'Git', category: 'tools' },
    { name: 'VS Code', category: 'tools' },
    { name: 'Neo(Vim)', category: 'tools' },
    { name: 'Vitest', category: 'tools' },
    { name: 'Jest', category: 'tools' },
    { name: 'Linux', category: 'tools' },
    { name: 'FastAPI', category: 'backend' },
    { name: 'Socket.io', category: 'backend' },
    { name: 'Redis', category: 'database' },
    { name: 'Flutter', category: 'frontend' },
    { name: 'WebRTC', category: 'backend' },
    { name: 'Gemini API', category: 'ai' },
    { name: 'OpenAI API', category: 'ai' },
    { name: 'Groq', category: 'ai' },
    { name: 'Whisper', category: 'ai' },
    { name: 'OpenCV', category: 'ai' },
] as const satisfies ReadonlyArray<TechItem>;

export const openSourcePRs = [
    {
        id: 't3code-12567',
        title: 'fix(desktop): raise the window when a thread notification is clicked',
        description: 'Bug Fix',
        repo: 'pingdotgg/t3code',
        repoUrl: 'https://github.com/pingdotgg/t3code',
        prUrl: 'https://github.com/pingdotgg/t3code/pull/12567',
        prNumber: 12567,
        status: 'merged',
        date: '2026-10-20',
        featured: true,
    },
    {
        id: 'picard-2025',
        title: 'PICARD-2025: Add file path to metadatabox',
        description: 'Feature Addition',
        repo: 'metabrainz/picard',
        repoUrl: 'https://github.com/metabrainz/picard',
        prUrl: 'https://github.com/metabrainz/picard/pull/2563',
        prNumber: 2563,
        status: 'merged',
        date: '2024-12-28',
        featured: true,
    },
    {
        id: 'picard-3000',
        title: 'PICARD-3000: Children\'s Music is shown as "Children\'s Music" in Picard',
        description: 'Bug Fix',
        repo: 'metabrainz/picard',
        repoUrl: 'https://github.com/metabrainz/picard',
        prUrl: 'https://github.com/metabrainz/picard/pull/2548',
        prNumber: 2548,
        status: 'merged',
        date: '2024-11-05',
        featured: true,
    },
] as const satisfies ReadonlyArray<{
    id: string;
    title: string;
    description: string;
    repo: string;
    repoUrl: string;
    prUrl: string;
    prNumber: number;
    status: 'merged' | 'open' | 'closed';
    date: string;
    featured: boolean;
}>;

export interface Experience {
    title: string;
    company: string;
    location: string;
    period: string;
    description: string;
    technologies?: string[];
}

export const experiences = [
    {
        title: 'Research Intern',
        company: 'National Institute of Technology',
        location: 'Silchar',
        period: 'June - July 2026',
        description:
            'Worked under Dr. Ram Kumar Karsh on a multimodal deep learning pipeline that predicts coronary artery disease from OCTA retinal imaging and clinical data, fusing self-supervised (SimCLR) ConvNeXt encoders, segmentation-derived vascular biomarkers, and a tabular MLP into a calibrated eight-cohort classifier, and benchmarking six segmentation architectures (U-Net, U-Net++, Attention U-Net, DeepLabV3+, SegFormer) within the same controlled pipeline.',
        technologies: [
            'Python',
            'PyTorch',
            'ConvNeXt',
            'SimCLR',
            'Transformers',
            'OpenCV',
            'scikit-learn',
            'NumPy',
        ],
    },
    {
        title: 'Web Development CoLead',
        company: 'Google Developer Group on Campus - Gauhati University',
        location: 'Guwahati',
        period: 'September 2025 - May 2026',
        description:
            'Led the web development team to create and maintain web applications for various campus events and initiatives.',
    },
    {
        title: 'Full Stack Developer Intern',
        company: 'FRINT',
        location: 'Guwahati',
        period: 'March - April 2026',
        description:
            'Built an enterprise-grade AI proctoring system as a multi-service monorepo: React + Vite frontend, Express/Socket.io gateway, Python FastAPI microservices for AI/ML processing (Whisper STT, MediaPipe/OpenCV for computer vision), MongoDB + Redis for data, and Groq and Gemini for intelligent candidate monitoring and analysis.',
        technologies: [
            'React.js',
            'TypeScript',
            'Python',
            'FastAPI',
            'Node.js',
            'Express',
            'Socket.io',
            'MongoDB',
            'Redis',
            'WebRTC',
            'Groq',
            'Gemini',
            'Whisper',
            'MediaPipe',
            'OpenCV',
        ],
    },
    {
        title: 'Research Intern',
        company: 'National Institute of Technology',
        location: 'Silchar',
        period: 'June - July 2025',
        description:
            'Worked under Dr. Ram Kumar Karsh to develop a real-time Indian Sign Language recognition system using a hybrid 2D Convolutional Neural Network + LSTM architecture trained on a custom video dataset.',
        technologies: ['Python', 'TensorFlow', 'Keras', 'OpenCV', 'MediaPipe', 'Seaborn'],
    },
] as const satisfies ReadonlyArray<Experience>;

export const socialLinks = [
    { emoji: '🐙', label: 'GitHub', href: siteConfig.github },
    { emoji: '🐦', label: 'Twitter', href: siteConfig.twitter },
    { emoji: '💼', label: 'LinkedIn', href: siteConfig.linkedin },
    { emoji: '💬', label: 'Discord', href: siteConfig.discord },
    { emoji: '✉️', label: 'Email', href: `mailto:${siteConfig.email}` },
] as const;

export const techCategories = [
    { key: 'frontend', label: 'Frontend' },
    { key: 'backend', label: 'Backend' },
    { key: 'database', label: 'Database' },
    { key: 'ai', label: 'AI / LLMs' },
    { key: 'tools', label: 'Tools' },
    { key: 'devops', label: 'DevOps' },
] as const;

export function getCurrentExperience() {
    return experiences.find((experience) => experience.period.includes('Present'));
}
