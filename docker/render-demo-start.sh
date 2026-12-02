#!/usr/bin/env bash
set -euo pipefail

export API_PORT="${PORT:?Render did not set PORT}"
export CORS_ORIGIN="${RENDER_EXTERNAL_URL:?Render did not set RENDER_EXTERNAL_URL}"
export DEMO_WEB_ROOT="$PWD/apps/web/dist"
export SHADOW_DATABASE_URL="mysql://unused:unused@127.0.0.1:3306/unused_shadow"

test -f "$DEMO_WEB_ROOT/index.html"
node --input-type=module -e '
  import { loadEnvironment } from "./apps/api/src/config/env.js";
  loadEnvironment();
  try {
    const url = new URL(process.env.DATABASE_URL);
    if (url.searchParams.getAll("sslaccept").join(",") !== "strict") {
      throw new Error();
    }
  } catch {
    console.error("Set DATABASE_URL to a MySQL URL with sslaccept=strict.");
    process.exit(1);
  }
'

npm run db:deploy

exec node apps/api/src/scripts/superviseRenderDemo.js
