import {Handler, APIGatewayProxyEvent, APIGatewayProxyResult} from "aws-lambda";

export const handler: Handler = async (
  event: APIGatewayProxyEvent,
): Promise<APIGatewayProxyResult> => {
  console.log("TypeScript Lambda triggered!");
  console.error("TypeScript Lambda error!");
  console.warn("TypeScript Lambda warning!");
  console.debug("TypeScript Lambda debug!");
  console.info("TypeScript Lambda info!");
  console.trace("TypeScript Lambda trace!");

  return {
    statusCode: 200,
    body: JSON.stringify({
      message: "Hello from TypeScript!",
      input: event.queryStringParameters,
    }),
  };
};
