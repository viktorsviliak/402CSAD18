import { describe, expect, it } from "vitest";
import { add } from "../src/calculator.js";

describe("calculator", () => {
  it("BasicAddition", () => {
    expect(add(2, 3)).toBe(5);
  });
});
