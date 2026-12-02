import { describe, test, expect, beforeEach, vi } from 'vitest';
import { mockNuxtImport, registerEndpoint } from '@nuxt/test-utils/runtime';
import { setResponseStatus } from 'h3';
import { useApi } from '~/composables/useApi';
import { useAuthentication } from '~/composables/useAuthentication';
import useBaseUrl from '~/composables/useBaseUrl';
import { useFlashMessage } from '~/composables/useFlashMessage';
import { showApiError, showWarningMessage } from '~/utils/misc';
import type { Vendor } from '~/types/apiResponse';

const { navigateToMock, currentRoute } = vi.hoisted(() => ({
  navigateToMock: vi.fn(),
  currentRoute: { path: '/', fullPath: '/' },
}));

mockNuxtImport('navigateTo', () => navigateToMock);
mockNuxtImport('useRoute', () => () => currentRoute);

const setRoute = (fullPath: string) => {
  currentRoute.fullPath = fullPath;
  currentRoute.path = fullPath.split('?')[0]!;
};

const respondWith = (path: string, status: number, body: object, method: 'GET' | 'POST' = 'GET') => {
  const { baseUrl } = useBaseUrl();
  registerEndpoint(`${baseUrl.value}${path}`, {
    method,
    handler: (event) => {
      setResponseStatus(event, status);
      return body;
    },
    once: true,
  });
};

const unauthorizedBody = { error: 'You need to sign in or sign up before continuing.' };

describe('useApi 401 redirect', () => {
  beforeEach(() => {
    navigateToMock.mockReset();
    setRoute('/');
    useFlashMessage().clearFlashMessage();
  });

  test('redirects to the vendor sign-in page on 401 under /vendors', async() => {
    setRoute('/vendors/shops?page=2');
    respondWith('/shops', 401, unauthorizedBody);

    const { error } = await useApi().callApi('/shops', 'GET');

    expect(error?.status).toBe(401);
    expect(error?.redirected).toBe(true);
    expect(navigateToMock).toHaveBeenCalledWith({
      path: '/vendors/sign-in',
      query: { unauthorized: '1', redirect: '/vendors/shops?page=2' },
    });
  });

  test('showApiError keeps the sign-in warning for a redirected 401 (e.g. a button action)', async() => {
    setRoute('/vendors/shops/1');
    respondWith('/shops/1', 401, unauthorizedBody);
    const { error } = await useApi().callApi('/shops/1', 'GET');
    // What the sign-in page does after the redirect:
    showWarningMessage('Please sign in to continue');

    // What the calling page's error branch does afterwards:
    showApiError(error!);

    const { flashMessage, flashType } = useFlashMessage().getFlashMessageStatus();
    expect(flashType.value).toBe('warning');
    expect(flashMessage.value).toBe('Please sign in to continue');
  });

  test('redirects to the customer sign-in page on 401 under /customers', async() => {
    setRoute('/customers/orders');
    respondWith('/orders', 401, unauthorizedBody);

    await useApi().callApi('/orders', 'GET');

    expect(navigateToMock).toHaveBeenCalledWith({
      path: '/customers/sign-in',
      query: { unauthorized: '1', redirect: '/customers/orders' },
    });
  });

  test('does not redirect outside /vendors and /customers', async() => {
    setRoute('/');
    respondWith('/shops', 401, unauthorizedBody);

    const { error } = await useApi().callApi('/shops', 'GET');

    expect(error?.status).toBe(401);
    expect(error?.redirected).toBeUndefined();
    expect(navigateToMock).not.toHaveBeenCalled();
  });

  test('does not redirect when already on the sign-in page', async() => {
    setRoute('/vendors/sign-in');
    respondWith('/shops', 401, unauthorizedBody);

    await useApi().callApi('/shops', 'GET');

    expect(navigateToMock).not.toHaveBeenCalled();
  });

  test('does not redirect when redirectOnUnauthorized is false', async() => {
    setRoute('/vendors/shops');
    respondWith('/shops', 401, unauthorizedBody);

    const { error } = await useApi().callApi('/shops', 'GET', {}, {}, { redirectOnUnauthorized: false });

    expect(error?.status).toBe(401);
    expect(navigateToMock).not.toHaveBeenCalled();
  });

  test('does not redirect on other errors', async() => {
    setRoute('/vendors/shops');
    respondWith('/shops', 422, { errors: ['Invalid'] });

    const { error } = await useApi().callApi('/shops', 'GET');

    expect(error?.status).toBe(422);
    expect(error?.redirected).toBeUndefined();
    expect(navigateToMock).not.toHaveBeenCalled();
  });

  test('showApiError still shows errors that were not redirected', async() => {
    showApiError({ status: 422, data: { errors: ['Name is invalid'] }, message: 'x' });

    const { flashMessage, flashType } = useFlashMessage().getFlashMessageStatus();
    expect(flashType.value).toBe('error');
    expect(flashMessage.value).toBe('Name is invalid');
  });

  test('useAuthentication getUser does not redirect on 401 (signed out)', async() => {
    setRoute('/vendors/shops');
    respondWith('/vendors/me', 401, unauthorizedBody);

    const { getUser, currentUser } = useAuthentication<Vendor>('vendor', 'vendors');
    const { error } = await getUser();

    expect(error?.status).toBe(401);
    expect(currentUser.value).toBeNull();
    expect(navigateToMock).not.toHaveBeenCalled();
  });

  test('useAuthentication loginUser does not redirect on 401 (wrong password)', async() => {
    setRoute('/vendors/sign-in');
    respondWith('/vendors/sign_in', 401, { error: 'Invalid Email or password.' }, 'POST');

    const { loginUser } = useAuthentication<Vendor>('vendor', 'vendors');
    const { error } = await loginUser('a@example.com', 'wrong');

    expect(error?.data).toEqual({ error: 'Invalid Email or password.' });
    expect(navigateToMock).not.toHaveBeenCalled();
  });
});
