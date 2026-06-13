import z from "zod";

const DEFAULT_DB_FILE_NAME = "file:data.sqlite";
const DEFAULT_PORT = 3000;

const EnvSchema = z.object({
  DB_FILE_NAME: z.string().default(DEFAULT_DB_FILE_NAME),
  PORT: z.number().default(DEFAULT_PORT),
});

const env = EnvSchema.parse(process.env);

export default env;
