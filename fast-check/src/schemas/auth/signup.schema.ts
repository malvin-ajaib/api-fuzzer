import { z } from "zod";
import { ZodFastCheck } from "zod-fast-check";

export const SignupSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
});

export const signupArbitrary = ZodFastCheck().inputOf(SignupSchema);