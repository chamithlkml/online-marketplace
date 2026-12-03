import { describe, test, expect, beforeEach, afterEach, vi } from 'vitest';
import { mountSuspended, registerEndpoint } from '@nuxt/test-utils/runtime';
import { readBody, setResponseStatus } from 'h3';
import { VAutocomplete } from 'vuetify/components';
import useBaseUrl from '~/composables/useBaseUrl';
import { useFlashMessage } from '~/composables/useFlashMessage';
import ShopPage from '~/pages/vendors/shops/[id]/index.vue';

const shop = {
  id: 1, name: 'Coffee Corner', slug: 'coffee-corner', status: 'active',
  average_rating: '0.0', reviews_count: 0,
};
const categories = [
  { id: 1, category_id: null, name: 'Food', slug: 'food', position: null },
  { id: 2, category_id: null, name: 'Toys', slug: 'toys', position: null },
];

let createBody: unknown;
let createStatus = 201;
let categoriesStatus = 200;

describe('vendors/shops/[id] page', () => {
  let mounted: { unmount: () => void } | undefined;

  beforeEach(() => {
    createBody = undefined;
    createStatus = 201;
    categoriesStatus = 200;
    useFlashMessage().clearFlashMessage();

    const { baseUrl } = useBaseUrl();
    registerEndpoint(`${baseUrl.value}/shops/1`, { method: 'GET', handler: () => shop });
    registerEndpoint(`${baseUrl.value}/categories`, {
      method: 'GET',
      handler: (event) => {
        setResponseStatus(event, categoriesStatus);
        return categoriesStatus === 200
          ? { pagy: { page: 1, last: 1, count: 2 }, data: categories }
          : { errors: ['Could not load categories'] };
      },
    });
    registerEndpoint(`${baseUrl.value}/shops/1/products`, {
      method: 'POST',
      handler: async(event) => {
        createBody = await readBody(event);
        setResponseStatus(event, createStatus);
        return createStatus === 201
          ? { id: 10, shop_id: 1, category_id: 2, title: 'Robot', description: null, status: 'draft', category_name: 'Toys', shop_name: 'Coffee Corner' }
          : { errors: ['Title has already been taken'] };
      },
    });
  });

  afterEach(() => {
    mounted?.unmount();
    mounted = undefined;
    clearNuxtData('shop-1');
  });

  const mountPage = async() => {
    const wrapper = await mountSuspended(ShopPage, { route: '/vendors/shops/1' });
    mounted = wrapper;
    await vi.waitFor(() => expect(wrapper.find('[data-testid="shop-header"]').exists()).toBe(true));
    return wrapper;
  };

  const openForm = async(wrapper: Awaited<ReturnType<typeof mountPage>>) => {
    await wrapper.find('[data-testid="create-product-button"]').trigger('click');
    await vi.waitFor(() => expect(wrapper.findComponent(VAutocomplete).props('items')).toEqual(categories));
  };

  const fillAndSubmit = async(wrapper: Awaited<ReturnType<typeof mountPage>>) => {
    await wrapper.findComponent(VAutocomplete).setValue(2);
    await wrapper.find('[data-testid="product-title-input"] input').setValue('Robot');
    await wrapper.find('form').trigger('submit');
  };

  test('shows the "Shop: <name>" header', async() => {
    const wrapper = await mountPage();

    expect(wrapper.find('[data-testid="shop-header"]').text()).toBe('Shop: Coffee Corner');
  });

  test('the Create a Product button opens the form with categories from GET /categories', async() => {
    const wrapper = await mountPage();
    expect(wrapper.find('[data-testid="create-product-form"]').exists()).toBe(false);

    await openForm(wrapper);

    expect(wrapper.find('[data-testid="create-product-form"]').exists()).toBe(true);
    expect(wrapper.find('[data-testid="create-product-button"]').exists()).toBe(false);
    expect(wrapper.find('[data-testid="shop-header"]').text()).toBe('Shop: Coffee Corner');
  });

  test('submitting creates the product, shows a success flash and goes back to the shop view', async() => {
    const wrapper = await mountPage();
    await openForm(wrapper);

    await fillAndSubmit(wrapper);

    const { flashMessage, flashType } = useFlashMessage().getFlashMessageStatus();
    await vi.waitFor(() => {
      expect(createBody).toEqual({ product: { category_id: 2, title: 'Robot', description: null } });
      expect(flashType.value).toBe('success');
      expect(flashMessage.value).toBe('Product created successfully');
      expect(wrapper.find('[data-testid="create-product-form"]').exists()).toBe(false);
      expect(wrapper.find('[data-testid="create-product-button"]').exists()).toBe(true);
    });
  });

  test('an API error shows an error flash and keeps the form open and enabled', async() => {
    createStatus = 422;
    const wrapper = await mountPage();
    await openForm(wrapper);

    await fillAndSubmit(wrapper);

    const { flashMessage, flashType } = useFlashMessage().getFlashMessageStatus();
    await vi.waitFor(() => {
      expect(flashType.value).toBe('error');
      expect(flashMessage.value).toBe('Title has already been taken');
    });
    expect(wrapper.find('[data-testid="create-product-form"]').exists()).toBe(true);
    await vi.waitFor(() => {
      expect(wrapper.find('[data-testid="product-title-input"] input').attributes('disabled')).toBeUndefined();
      expect(wrapper.find('[data-testid="create-product-submit"]').classes()).not.toContain('v-btn--loading');
    });
  });

  test('a failed GET /categories shows an error flash and stops the loading state', async() => {
    categoriesStatus = 500;
    const wrapper = await mountPage();
    await wrapper.find('[data-testid="create-product-button"]').trigger('click');

    const { flashMessage, flashType } = useFlashMessage().getFlashMessageStatus();
    await vi.waitFor(() => {
      expect(flashType.value).toBe('error');
      expect(flashMessage.value).toBe('Could not load categories');
      expect(wrapper.findComponent(VAutocomplete).props('loading')).toBe(false);
    });
  });

  test('Cancel closes the form', async() => {
    const wrapper = await mountPage();
    await openForm(wrapper);

    await wrapper.find('[data-testid="create-product-cancel"]').trigger('click');

    await vi.waitFor(() => expect(wrapper.find('[data-testid="create-product-form"]').exists()).toBe(false));
  });
});
