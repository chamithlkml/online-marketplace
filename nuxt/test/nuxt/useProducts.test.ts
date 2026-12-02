import { describe, test, expect } from 'vitest';
import { registerEndpoint } from '@nuxt/test-utils/runtime';
import { readBody, setResponseStatus } from 'h3';
import useBaseUrl from '~/composables/useBaseUrl';
import { useProducts } from '~/composables/useProducts';

const product = {
  id: 10, category_id: 2, shop_id: 1, title: 'Robot', description: 'A toy robot',
  status: 'draft', category_name: 'Toys', shop_name: 'Coffee Corner',
};

describe('useProducts', () => {
  test('createProduct posts the product to its shop and returns it', async() => {
    const { baseUrl } = useBaseUrl();
    let receivedBody: unknown;
    registerEndpoint(`${baseUrl.value}/shops/1/products`, {
      method: 'POST',
      handler: async(event) => {
        receivedBody = await readBody(event);
        setResponseStatus(event, 201);
        return product;
      },
      once: true,
    });

    const { data, error } = await useProducts().createProduct(1, {
      category_id: 2, title: 'Robot', description: 'A toy robot',
    });

    expect(error).toBeUndefined();
    expect(data).toMatchObject(product);
    expect(receivedBody).toEqual({ product: { category_id: 2, title: 'Robot', description: 'A toy robot' } });
  });

  test('createProduct sends a null description when none is given', async() => {
    const { baseUrl } = useBaseUrl();
    let receivedBody: unknown;
    registerEndpoint(`${baseUrl.value}/shops/1/products`, {
      method: 'POST',
      handler: async(event) => {
        receivedBody = await readBody(event);
        return { ...product, description: null };
      },
      once: true,
    });

    await useProducts().createProduct(1, { category_id: 2, title: 'Robot' });

    expect(receivedBody).toEqual({ product: { category_id: 2, title: 'Robot', description: null } });
  });

  test('createProduct returns an error object on a 422', async() => {
    const { baseUrl } = useBaseUrl();
    registerEndpoint(`${baseUrl.value}/shops/1/products`, {
      method: 'POST',
      handler: (event) => {
        setResponseStatus(event, 422);
        return { errors: ['Title has already been taken'] };
      },
      once: true,
    });

    const { data, error } = await useProducts().createProduct(1, { category_id: 2, title: 'Robot' });

    expect(data).toBeUndefined();
    expect(error?.status).toBe(422);
    expect(error?.data).toMatchObject({ errors: ['Title has already been taken'] });
  });
});
