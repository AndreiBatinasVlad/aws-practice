import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { AppModule } from './app.module';
import type { Callback, Handler } from 'aws-lambda';
import { configure } from '@codegenie/serverless-express';

let cachedServer: Handler;

async function bootstrapLambda(): Promise<Handler> {
  const app = await NestFactory.create(AppModule);
  app.setGlobalPrefix('backend');
  await app.init();
  const expressApp = app.getHttpAdapter().getInstance();
  return configure({ app: expressApp });
}

export const handler: Handler = async (event, context, callback: Callback) => {
  cachedServer = cachedServer ?? (await bootstrapLambda());
  return cachedServer(event, context, callback);
};

async function bootstrapLocal() {
  const app = await NestFactory.create(AppModule);
  app.setGlobalPrefix('backend');
  await app.listen(3000);
}

// Never start the HTTP server in Lambda. Webpack rewrites `require.main === module` so it
// matches the bundle entry when Lambda loads this file — that wrongly ran bootstrapLocal() there.
if (!process.env.AWS_LAMBDA_FUNCTION_NAME && require.main === module) {
  void bootstrapLocal();
}
