# NestJS on AWS Lambda (mini project)

NestJS runs behind **API Gateway HTTP API** (v2) as a single **Lambda** function. HTTP events are adapted with **`@codegenie/serverless-express`** (`configure` integration). Infrastructure is **Terraform**.

## Layout

| Path | Purpose |
|------|---------|
| `lambda-server/` | Nest app: `handler` in `src/main.ts`, Webpack via `nest-cli.json` + `webpack.config.js` |
| `lambda-server/scripts/package-lambda.sh` | Runs Webpack build, then `npm ci --omit=dev` inside `dist/` |
| `lambda-server/dist/` | After `package:lambda`: Webpack `main.js` + production `node_modules` (gitignored); Terraform zips this |
| `terraform/` | S3 artifact bucket, Lambda, IAM, HTTP API routes |

## Prerequisites

- Node.js 18+ and npm
- [Terraform](https://www.terraform.io/) ≥ 1.x
- AWS credentials configured (`aws configure` or env vars)
- Bash (for `package:lambda`)

## Local development

```bash
cd lambda-server
npm install
npm run start:dev
```

The app uses global prefix **`backend`** (same as API Gateway). Example:

- `http://localhost:3000/backend/app` — `GET` / `POST` (see `AppController`)

Use **`nest build --tsc`** if you want a plain TypeScript compile without Webpack for a one-off check. Default **`nest build`** uses Webpack because `nest-cli.json` sets `"webpack": true`.

## Deploy to AWS

1. **Package the Lambda** (required: Nest’s default Webpack setup still **externalizes** `node_modules`, so dependencies must be installed beside `main.js`):

   ```bash
   cd lambda-server
   npm run package:lambda
   ```

2. **Apply Terraform** (from `terraform/`):

   ```bash
   cd ../terraform
   terraform init
   terraform apply
   ```

3. **Call the API** — base URL from output `api_gateway_base_url`. Routes under **`/backend`** hit Lambda; other paths return 404 from API Gateway.

   ```bash
   API_URL=$(terraform output -raw api_gateway_base_url)
   curl "$API_URL/backend/app"
   curl -X POST "$API_URL/backend/app"
   ```

## Terraform outputs

- `api_gateway_base_url` — HTTP API invoke URL  
- `function_name` — Lambda name (`NestjsLambda`)  
- `bucket_name` — S3 bucket holding the deployment zip  

## Implementation notes

- **Handler:** `main.handler` (Webpack emits `dist/main.js`).
- **Webpack + Lambda:** the default Nest Webpack bundle is an IIFE that did not set the file’s `module.exports`, so **`main.handler` was undefined** in AWS. `webpack.config.js` sets `output.library.type: 'commonjs2'` so `require('main.js').handler` works.
- **Local server vs Lambda:** Webpack rewrites `require.main === module` so it matches the bundle entry when Lambda loads the file, which used to run `listen(3000)` on cold start. `src/main.ts` only runs `bootstrapLocal()` when **`AWS_LAMBDA_FUNCTION_NAME` is unset** (local `node dist/main` / similar).
- **Serverless Express:** use `import { configure } from '@codegenie/serverless-express'` (named export); a default import compiles to a broken `.default` at runtime for this CJS package.
- **ZIP artifacts:** `terraform/lambda-server.zip` is produced by Terraform’s `archive_file` and is gitignored at the repo root; **`lambda-server/dist/`** (with `node_modules` after packaging) is covered by the global **`dist/`** ignore.

## Troubleshooting

- **`500` / Internal Server Error** — check **CloudWatch Logs** for the Lambda. Common causes: forgot `package:lambda`, stale zip, or runtime errors in Nest bootstrap.
- **Reserved concurrency errors** — see Terraform `variables.tf` for `lambda_reserved_concurrent_executions` and AWS account unreserved concurrency limits.
