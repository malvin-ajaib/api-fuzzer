import fc from "fast-check"
import { Faker } from "@faker-js/faker"

export default function fakerToArb<TValue>(generator: (faker: Faker) => TValue) : fc.Arbitrary<TValue> {
    throw new Error("Method not implemented.");
}