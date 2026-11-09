import { test, expect } from 'vitest';
import useBaseUrl from '~/composables/useBaseUrl';

test('useBaseUrl', () => {
  const { baseUrl } = useBaseUrl();
  expect(baseUrl).toBeDefined();
});