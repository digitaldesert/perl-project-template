# Configuration

`app.json` is the tracked, non-secret configuration. The only setting in the
starter is `asset_mode`: `cdn` (default; browser Tailwind) or `static`
(compiled Tailwind CSS). A missing or invalid configuration fails closed with
HTTP 500. Configuration is injected into App::Web, not held in global state.

New environment-specific values belong in a documented, ignored
`conf/local.json` or host-injected environment variables **only after** an
explicit loader and precedence contract has been implemented. The starter does
not silently read local.json, environment INI files or .env. App records the
explicit environment label but loads this same app.json in both modes. A
derived Mojito project may implement its actual private INI configuration
contract; do not infer it from the starter or commit live .ini files. Never commit passwords, session secrets,
API keys, or production settings containing credentials.
