import { describe, expect, it } from "vitest";
import { type StoredLink, applyClicks } from "./storage";

const link = (code: string, clicks = 0): StoredLink => ({
  code,
  url: `https://example.com/${code}`,
  shortUrl: `/r/${code}`,
  clicks,
});

describe("applyClicks", () => {
  it("dopasowuje po kodzie, gdy w trakcie odświeżania doszedł nowy link", () => {
    const current = [link("new1"), link("aaaa", 1), link("bbbb", 2)];
    const result = applyClicks(current, [
      { code: "aaaa", clicks: 5 },
      { code: "bbbb", clicks: 7 },
    ]);
    expect(result.map((i) => [i.code, i.clicks])).toEqual([
      ["new1", 0],
      ["aaaa", 5],
      ["bbbb", 7],
    ]);
  });

  it("zostawia stary licznik bez wyniku i pomija kod spoza historii", () => {
    expect(applyClicks([link("aaaa", 3)], [{ code: "zzzz", clicks: 9 }])).toEqual([
      link("aaaa", 3),
    ]);
  });

  it("przyjmuje licznik równy zero", () => {
    expect(applyClicks([link("aaaa", 3)], [{ code: "aaaa", clicks: 0 }])[0].clicks).toBe(0);
  });
});
