import { describe, test, expect, beforeEach, afterEach, vi } from 'vitest';
import { mountSuspended, registerEndpoint } from '@nuxt/test-utils/runtime';
import { readBody, setResponseStatus } from 'h3';
import useBaseUrl from '~/composables/useBaseUrl';
import { useFlashMessage } from '~/composables/useFlashMessage';
import ShopsIndexPage from '~/pages/vendors/shops/index.vue';
import VendorSignInPage from '~/pages/vendors/sign-in.vue';

const UNAUTHORIZED_API_MESSAGE = 'You need to sign in or sign up before continuing.';

// AC: a signed-out vendor opens /vendors/shops and lands on /vendors/sign-in with a warning flash.
describe('401 on a vendor page redirects to the vendor sign-in page', () => {
  let mounted: { unmount: () => void } | undefined;

  beforeEach(() => {
    useFlashMessage().clearFlashMessage();
    const { baseUrl } = useBaseUrl();
    registerEndpoint(`${baseUrl.value}/shops`, {
      method: 'GET',
      handler: (event) => {
        setResponseStatus(event, 401);
        return { error: UNAUTHORIZED_API_MESSAGE };
      },
    });
  });

  afterEach(async() => {
    mounted?.unmount();
    mounted = undefined;
    clearNuxtData('shops');
    await useRouter().replace('/');
  });

  test('opening /vendors/shops signed out goes to /vendors/sign-in', async() => {
    mounted = await mountSuspended(ShopsIndexPage, { route: '/vendors/shops' });

    const route = useRouter().currentRoute;
    await vi.waitFor(() => {
      expect(route.value.path).toBe('/vendors/sign-in');
      expect(route.value.query).toMatchObject({ unauthorized: '1', redirect: '/vendors/shops' });
    });
  });

  test('the sign-in page shows the warning flash, not the API 401 message', async() => {
    mounted = await mountSuspended(VendorSignInPage, {
      route: '/vendors/sign-in?unauthorized=1&redirect=/vendors/shops',
    });

    const { flashMessage, flashType } = useFlashMessage().getFlashMessageStatus();
    expect(flashType.value).toBe('warning');
    expect(flashMessage.value).toBe('Please sign in to continue');
    expect(flashMessage.value).not.toBe(UNAUTHORIZED_API_MESSAGE);
  });

  test('the sign-in page shows no flash without the unauthorized flag', async() => {
    mounted = await mountSuspended(VendorSignInPage, { route: '/vendors/sign-in' });

    const { flashVisible } = useFlashMessage().getFlashMessageStatus();
    expect(flashVisible.value).toBe(false);
  });

  test('after signing in, the vendor goes back to the page they asked for', async() => {
    const { baseUrl } = useBaseUrl();
    let signInBody: unknown;
    registerEndpoint(`${baseUrl.value}/vendors/sign_in`, {
      method: 'POST',
      handler: async(event) => {
        signInBody = await readBody(event);
        return { id: 1, first_name: 'Test', last_name: 'Vendor', email: 'vendor@example.com' };
      },
      once: true,
    });
    // Stop the target page from hitting the mocked 401 /shops endpoint after the redirect.
    registerEndpoint(`${baseUrl.value}/shops`, {
      method: 'GET',
      handler: () => ({ pagy: { page: 1, last: 1, count: 0 }, data: [] }),
    });

    mounted = await mountSuspended(VendorSignInPage, {
      route: '/vendors/sign-in?unauthorized=1&redirect=/vendors/shops',
    });
    const wrapper = mounted as Awaited<ReturnType<typeof mountSuspended>>;
    await wrapper.find('input[type="email"]').setValue('vendor@example.com');
    await wrapper.find('input[type="password"]').setValue('1q2w3e4r');
    await wrapper.find('form').trigger('submit');

    const route = useRouter().currentRoute;
    await vi.waitFor(() => {
      expect(signInBody).toMatchObject({ vendor: { email: 'vendor@example.com' } });
      expect(route.value.path).toBe('/vendors/shops');
    });
  });

  test('an unsafe redirect value falls back to the dashboard', async() => {
    const { baseUrl } = useBaseUrl();
    registerEndpoint(`${baseUrl.value}/vendors/sign_in`, {
      method: 'POST',
      handler: () => ({ id: 1, first_name: 'Test', last_name: 'Vendor', email: 'vendor@example.com' }),
      once: true,
    });

    mounted = await mountSuspended(VendorSignInPage, {
      route: '/vendors/sign-in?redirect=//evil.example.com',
    });
    const wrapper = mounted as Awaited<ReturnType<typeof mountSuspended>>;
    await wrapper.find('input[type="email"]').setValue('vendor@example.com');
    await wrapper.find('input[type="password"]').setValue('1q2w3e4r');
    await wrapper.find('form').trigger('submit');

    const route = useRouter().currentRoute;
    await vi.waitFor(() => expect(route.value.path).toBe('/vendors/dashboard'));
  });
});
