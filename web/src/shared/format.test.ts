import { describe, expect, it } from 'vitest';

import { formatNaira, formatNairaCompact, formatRelativeDay, titleCase } from './format';

describe('formatNairaCompact', () => {
  it('formats millions', () => {
    expect(formatNairaCompact(482_000_000)).toBe('₦4.82m'); // 4,820,000 naira
  });
  it('formats thousands', () => {
    expect(formatNairaCompact(97_000_000)).toBe('₦970k'); // 970,000 naira
  });
  it('formats small amounts', () => {
    expect(formatNairaCompact(54_000)).toBe('₦540');
  });
  it('handles negatives', () => {
    expect(formatNairaCompact(-1_460_000_000)).toBe('-₦14.6m');
  });
  it('trims trailing zeros', () => {
    expect(formatNairaCompact(100_000_000)).toBe('₦1m');
  });
});

describe('formatNaira', () => {
  it('formats full naira with separators', () => {
    expect(formatNaira(482_000_000)).toBe('₦4,820,000');
  });
});

describe('formatRelativeDay', () => {
  it('labels today', () => {
    expect(formatRelativeDay(new Date().toISOString())).toBe('Today');
  });
});

describe('titleCase', () => {
  it('humanizes snake_case', () => {
    expect(titleCase('land_prep')).toBe('Land Prep');
  });
});
