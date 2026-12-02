import type { FetchError } from 'ofetch'
import type { ApiResponse, ErrorResponse, ApiError, RequestMethod, CallApiOptions } from '~/types/apiResponse';
import useBaseUrl from "~/composables/useBaseUrl";
import { signInPathFor } from '~/utils/authRedirect';

export const useApi = () => {
  const { baseUrl } = useBaseUrl();
  // Captured in setup, so this is the page being rendered (also during SSR and Suspense).
  const route = useRoute();
  // navigateTo needs the Nuxt context, which is lost after an `await` on the server, so keep it here.
  const nuxtApp = useNuxtApp();
  // On SSR, forward the browser's cookies (auth_token) to the Rails API.
  const forwardedHeaders = import.meta.server ? useRequestHeaders(['cookie']) : {};

  // Send the user to the sign-in page of the current app area (/vendors or /customers).
  // The sign-in page shows the warning flash from the `unauthorized` query flag, because
  // flash state set during SSR does not survive a server redirect.
  // Returns true when it navigated.
  const redirectToSignIn = async(): Promise<boolean> => {
    const signInPath = signInPathFor(route.path);
    if (!signInPath || route.path === signInPath) return false;

    await nuxtApp.runWithContext(() =>
      navigateTo({ path: signInPath, query: { unauthorized: '1', redirect: route.fullPath } }),
    );
    return true;
  };

  const callApi = async<T>(
    path: string,
    method: RequestMethod,
    extraHeaders: { [key: string]: string } = {},
    payload: unknown = {},
    options: CallApiOptions = {},
  ): Promise<ApiResponse<T>> => {
    try {
      const response = await $fetch.raw(`${baseUrl.value}${path}`, {
        method,
        headers: {
          'Accept': 'application/json',
          ...forwardedHeaders,
          ...extraHeaders
        },
        ...(["GET", "HEAD"].includes(method) ? {} : { body: payload as Record<string, unknown> }),
        credentials: 'include',
      });

      return { data: response._data as T };
    } catch (err) {
      const fetchError = err as FetchError<ErrorResponse>;
      const redirected = fetchError.statusCode === 401 && options.redirectOnUnauthorized !== false
        ? await redirectToSignIn()
        : false;
      return {
        error: {
          status: fetchError.statusCode,
          data: fetchError.data,
          message: fetchError.message,
          ...(redirected ? { redirected } : {}),
        } as ApiError,
      };
    }
  }

  return {
    callApi,
  }
};
