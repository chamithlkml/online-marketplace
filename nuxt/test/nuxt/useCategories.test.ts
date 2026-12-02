import { describe, test, expect } from 'vitest';
import { registerEndpoint } from '@nuxt/test-utils/runtime';
import { getQuery, setResponseStatus } from 'h3';
import useBaseUrl from '~/composables/useBaseUrl';
import { useCategories } from '~/composables/useCategories';

const categories = [
  { id: 1, category_id: null, name: 'Food', slug: 'food', position: null },
  { id: 2, category_id: null, name: 'Toys', slug: 'toys', position: null },
];

describe('useCategories', () => {
  test('getCategories returns the categories and asks for up to 100 sorted by name', async() => {
    const { baseUrl } = useBaseUrl();
    let receivedQuery: Record<string, unknown> = {};
    registerEndpoint(`${baseUrl.value}/categories`, {
      method: 'GET',
      handler: (event) => {
        receivedQuery = getQuery(event);
        return { pagy: { page: 1, last: 1, count: 2 }, data: categories };
      },
    });

    const { data, error } = await useCategories().getCategories();

    expect(error).toBeUndefined();
    expect(data?.data).toEqual(categories);
    expect(receivedQuery).toMatchObject({ 'page[limit]': '100', 'q[s]': 'name asc' });
  });

  test('getCategories returns an error object when the API fails', async() => {
    const { baseUrl } = useBaseUrl();
    registerEndpoint(`${baseUrl.value}/categories`, {
      method: 'GET',
      handler: (event) => {
        setResponseStatus(event, 500);
        return { errors: ['Something went wrong'] };
      },
    });

    const { data, error } = await useCategories().getCategories();

    expect(data).toBeUndefined();
    expect(error?.status).toBe(500);
    expect(error?.data).toMatchObject({ errors: ['Something went wrong'] });
  });
});
