# Project Plan: Streamer.jl

## 1. Project Goals
- **Simplicity & Minimalism:** Maintain a lightweight codebase with as few dependencies as possible, primarily relying on `HTTP.jl`.
- **Composable UI:** Build web pages from reusable "blocks" that can be easily nested and combined.
- **Dynamic Interactivity:** Utilize [HTMX](https://htmx.org/) for attribute-driven frontend updates, avoiding the need for complex JavaScript frameworks.
- **High Performance:** Leverage Julia's `Threads.@spawn` for efficient, concurrent request handling.

## 2. Approach
- **Block-Based Architecture:** Define HTML elements as "Blocks" (Julia structs or functions) that encapsulate both structure and state.
- **Template-Driven Rendering:** Use [HypertextLiteral.jl](https://github.com/JuliaGPU/HypertextLiteral.jl) to generate the block's markup. This provides a safe, Julia-native way to handle HTML escaping and attribute interpolation while maintaining high performance.
- **HTMX for Dynamic Content:** Integrate HTMX directly into blocks. When a user interacts with a block, HTMX will request updated HTML fragments from the Julia server, allowing for partial page updates.
- **State Management:** Keep the API simple for managing data that drives block updates.

## 3. Architecture
- **Core Server:** Built on `HTTP.jl`. A simple router will handle standard page requests and HTMX-specific fragment requests.
- **Block System:**
    - **Structure:** Each Block will represent a piece of the DOM.
    - **Composition:** Blocks can be composed of other Blocks.
    - **Updates:** Blocks can define endpoints that return updated versions of themselves or other fragments.
- **Concurrency Model:** All asynchronous operations and non-blocking I/O will utilize `Threads.@spawn` to maximize throughput.

## 4. Implementation Guidelines
- **Naming Conventions:**
    - Structs: `PascalCase` (e.g., `NavBlock`).
    - Variables: `camelCase` (e.g., `currentData`).
    - Constants: `ALL_CAPS` (e.g., `SERVER_PORT`).
- **Dependencies:** Use `Pkg.add("dependencyName")` for any new libraries. Avoid manual edits to `Project.toml` or `Manifest.toml`.

## 5. Initial Roadmap
1. **Foundation:** Set up a basic `HTTP.jl` server and routing mechanism.
2. **Block Primitive:** Define the base structure for "Blocks" and how they render to HTML.
3. **HTMX Integration:** Implement a simple example of a block that updates itself via HTMX.
4. **Composition Utility:** Develop helper functions for nesting and composing blocks into full pages.
