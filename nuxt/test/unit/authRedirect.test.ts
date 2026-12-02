import { describe, test, expect } from 'vitest';
import { signInPathFor, safeRedirectPath } from '../../app/utils/authRedirect';

describe('signInPathFor', () => {
  test.each([
    ['/vendors/shops', '/vendors/sign-in'],
    ['/vendors', '/vendors/sign-in'],
    ['/customers/orders/1', '/customers/sign-in'],
    ['/', null],
    ['/vendorsx/shops', null],
    ['/about', null],
  ])('%s -> %s', (path, expected) => {
    expect(signInPathFor(path)).toBe(expected);
  });
});

describe('safeRedirectPath', () => {
  test('keeps an internal path', () => {
    expect(safeRedirectPath('/vendors/shops?page=2', '/fallback')).toBe('/vendors/shops?page=2');
  });

  test.each([
    [undefined],
    [['/vendors/shops']],
    ['https://evil.example.com'],
    ['//evil.example.com'],
    ['/\\evil.example.com'],
    ['vendors/shops'],
  ])('falls back for %j', (value) => {
    expect(safeRedirectPath(value, '/fallback')).toBe('/fallback');
  });
});
