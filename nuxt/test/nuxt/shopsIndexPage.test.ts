import { describe, test, expect, beforeEach, afterEach, vi } from 'vitest';
import { mountSuspended, registerEndpoint } from '@nuxt/test-utils/runtime';
import { getQuery, setResponseStatus } from 'h3';
import useBaseUrl from '~/composables/useBaseUrl';
import { useFlashMessage } from '~/composables/useFlashMessage';
import ShopsIndexPage from '~/pages/vendors/shops/index.vue';
import type { Shop } from '~/types/apiResponse';

const shops = [
  { id: 1, name: 'Coffee Corner', slug: 'coffee-corner', status: 'active' },
  { id: 2, name: 'Book Nook', slug: 'book-nook', status: 'pending' },
  { id: 3, name: 'Cofe Beans', slug: 'cofe-beans', status: 'active' },
] as unknown as Shop[];

let receivedQueries: Record<string, unknown>[] = [];
let failRequests = false;

const pagy = (count: number) => ({
  page: 1, last: 1, count, previous_url: null, next_url: null, last_url: null,
});

describe('vendors/shops index page', () => {
  beforeEach(() => {
    receivedQueries = [];
    failRequests = false;
    useFlashMessage().clearFlashMessage();

    const { baseUrl } = useBaseUrl();
    registerEndpoint(`${baseUrl.value}/shops`, {
      method: 'GET',
      handler: (event) => {
        const query = getQuery(event);
        receivedQueries.push(query);
        if (failRequests) {
          setResponseStatus(event, 500);
          return { errors: ['Something went wrong'] };
        }
        const term = String(query['q[name_i_cont]'] ?? '').toLowerCase();
        const data = shops.filter(s => s.name.toLowerCase().includes(term));
        return { pagy: pagy(data.length), data };
      },
    });
  });

  let mounted: { unmount: () => void } | undefined;
  const mountPage = async () => {
    const wrapper = await mountSuspended(ShopsIndexPage);
    mounted = wrapper;
    return wrapper;
  };

  // Unmount and drop the shared useAsyncData('shops') entry so each test gets a fresh page.
  afterEach(() => {
    mounted?.unmount();
    mounted = undefined;
    clearNuxtData('shops');
  });
  const lastQuery = () => receivedQueries[receivedQueries.length - 1] ?? {};

  test('renders the search field, search button and shop rows', async () => {
    const wrapper = await mountPage();

    expect(wrapper.find('[data-testid="shop-search-input"]').exists()).toBe(true);
    expect(wrapper.find('[data-testid="shop-search-button"]').text()).toContain('Search');
    await vi.waitFor(() => {
      expect(wrapper.text()).toContain('Coffee Corner');
      expect(wrapper.text()).toContain('Book Nook');
    });
  });

  test('each shop name links to its /vendors/shops/{id} page', async () => {
    const wrapper = await mountPage();
    await vi.waitFor(() => expect(wrapper.text()).toContain('Coffee Corner'));

    const link = wrapper.findAll('a').find(a => a.text() === 'Coffee Corner');
    expect(link?.attributes('href')).toBe('/vendors/shops/1');
  });

  test('submitting the form searches by name and resets to page 1', async () => {
    const wrapper = await mountPage();
    await vi.waitFor(() => expect(wrapper.text()).toContain('Book Nook'));

    await wrapper.find('[data-testid="shop-search-input"] input').setValue('cof');
    await wrapper.find('[data-testid="shop-search-form"]').trigger('submit');

    await vi.waitFor(() => {
      expect(lastQuery()['q[name_i_cont]']).toBe('cof');
      expect(lastQuery()['page[page]']).toBe('1');
      expect(wrapper.text()).toContain('Coffee Corner');
      expect(wrapper.text()).toContain('Cofe Beans');
      expect(wrapper.text()).not.toContain('Book Nook');
    }, { timeout: 2000 });
  });

  test('debounces quick submissions into one request', async () => {
    const wrapper = await mountPage();
    await vi.waitFor(() => expect(wrapper.text()).toContain('Book Nook'));
    const requestsBefore = receivedQueries.length;

    const input = wrapper.find('[data-testid="shop-search-input"] input');
    const form = wrapper.find('[data-testid="shop-search-form"]');
    await input.setValue('c');
    await form.trigger('submit');
    await input.setValue('book');
    await form.trigger('submit');

    await vi.waitFor(() => expect(lastQuery()['q[name_i_cont]']).toBe('book'), { timeout: 2000 });
    const searchRequests = receivedQueries.slice(requestsBefore);
    expect(searchRequests.filter(q => q['q[name_i_cont]'] === 'c')).toHaveLength(0);
  });

  test('clearing the search shows all shops again', async () => {
    const wrapper = await mountPage();
    const input = wrapper.find('[data-testid="shop-search-input"] input');
    const form = wrapper.find('[data-testid="shop-search-form"]');

    await input.setValue('book');
    await form.trigger('submit');
    await vi.waitFor(() => expect(wrapper.text()).not.toContain('Coffee Corner'), { timeout: 2000 });

    await input.setValue('');
    await form.trigger('submit');
    await vi.waitFor(() => {
      expect(lastQuery()['q[name_i_cont]']).toBeUndefined();
      expect(wrapper.text()).toContain('Coffee Corner');
      expect(wrapper.text()).toContain('Book Nook');
    }, { timeout: 2000 });
  });

  test('shows "No shops found" when nothing matches', async () => {
    const wrapper = await mountPage();
    await wrapper.find('[data-testid="shop-search-input"] input').setValue('zzz');
    await wrapper.find('[data-testid="shop-search-form"]').trigger('submit');

    await vi.waitFor(() => expect(wrapper.text()).toContain('No shops found'), { timeout: 2000 });
  });

  test('shows an error flash message when the API fails', async () => {
    const wrapper = await mountPage();
    failRequests = true;
    await wrapper.find('[data-testid="shop-search-input"] input').setValue('cof');
    await wrapper.find('[data-testid="shop-search-form"]').trigger('submit');

    const { flashMessage, flashType } = useFlashMessage().getFlashMessageStatus();
    await vi.waitFor(() => {
      expect(flashType.value).toBe('error');
      expect(flashMessage.value).toBe('Something went wrong');
    }, { timeout: 2000 });
  });
});
