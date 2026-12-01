import { describe, test, expect } from 'vitest';
import { registerEndpoint } from '@nuxt/test-utils/runtime';
import { getQuery, setResponseStatus } from 'h3';
import useBaseUrl from '~/composables/useBaseUrl';
import { useShops } from '~/composables/useShops';

describe('useShops', () => {
  test('getShops sends the query string and returns paginated shops', async () => {
    const { baseUrl } = useBaseUrl();
    let receivedQuery: Record<string, unknown> = {};
    registerEndpoint(`${baseUrl.value}/shops`, {
      method: 'GET',
      handler: (event) => {
        receivedQuery = getQuery(event);
        return {
          pagy: { page: 1, last: 1, count: 1, previous_url: null, next_url: null, last_url: null },
          data: [{ id: 1, name: 'Coffee Corner', slug: 'coffee-corner', status: 'active' }],
        };
      },
      once: true,
    });

    const { getShops } = useShops();
    const { data, error } = await getShops(ref('page[page]=1&q[name_i_cont]=cof'));

    expect(error).toBeUndefined();
    expect(receivedQuery).toMatchObject({ 'page[page]': '1', 'q[name_i_cont]': 'cof' });
    expect(data?.pagy.count).toBe(1);
    expect(data?.data[0]).toMatchObject({ name: 'Coffee Corner' });
  });

  test('getShops returns an error object when the API fails', async () => {
    const { baseUrl } = useBaseUrl();
    registerEndpoint(`${baseUrl.value}/shops`, {
      method: 'GET',
      handler: (event) => {
        setResponseStatus(event, 422);
        return { errors: ['Invalid search'] };
      },
      once: true,
    });

    const { getShops } = useShops();
    const { data, error } = await getShops(ref('q[unknown]=x'));

    expect(data).toBeUndefined();
    expect(error?.status).toBe(422);
    expect(error?.data).toMatchObject({ errors: ['Invalid search'] });
  });
});
