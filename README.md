# NOVA — A Living AI World

NOVA is an Android-oriented 3D world simulation built with Godot 4.

## Included in this first source foundation
- Lightweight 3D scene using the Compatibility renderer.
- A roaming character with local autonomous exploration.
- Chunk streaming: only a 5×5 region window around the character is loaded.
- Persistent local world memory for agent position and event history.
- A Groq HTTP client with JSON-only planning prompts and a restricted action vocabulary.
- A clean separation between world simulation, memory, agent, and AI networking.

## Important status
This is the first engineering foundation, **not a finished release APK**. The Groq client is present but is not yet wired into the agent's decision loop or a settings UI. Android secure storage, camera controls, object construction/editing, migration tests, and signed APK export are later implementation gates. Do not treat the current local wandering as model-driven autonomy.

## Run in Godot
1. Install Godot 4.4.1 or newer.
2. Import this folder as a project.
3. Press F6/F5 to run.

## Security
- Never commit API keys or keystores.
- The current Groq client accepts a key at runtime; do not hardcode a real key into source.
- Before release, move key persistence to Android Keystore-backed storage. A normal project config file is not sufficient protection.
- Never let model output execute code. Parse structured decisions and validate each action against an allowlist.

## Planned engineering gates
1. Camera controls, settings screen, and in-app API-key entry.
2. Android Keystore bridge and key lifecycle tests.
3. Groq planning loop with cooldowns, retry limits, JSON schema validation, and deterministic fallback.
4. World objects with stable IDs, transform editing, persistence, and undo.
5. Save migration, crash recovery, performance profiling, and automated tests.
6. Android export pipeline and persistent release signing.

## Device performance
Start with low draw distance and limited entities. The target device class has constrained RAM, so avoid unbounded scene growth and excessive AI requests.
