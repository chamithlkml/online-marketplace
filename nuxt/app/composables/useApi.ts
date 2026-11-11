import type { FetchError } from 'ofetch'
import type { ApiResponse, ErrorResponse, ApiError, RequestMethod } from '~/types/apiResponse'; 
import useBaseUrl from "~/composables/useBaseUrl";

export const useApi = () => {
  const { baseUrl } = useBaseUrl();
  // On SSR, forward the browser's cookies (auth_token) to the Rails API.
  const forwardedHeaders = import.meta.server ? useRequestHeaders(['cookie']) : {};
  const callApi = async<T>(path: string, method: RequestMethod, extraHeaders: { [key: string]: string } = {}, payload: unknown = {}): Promise<ApiResponse<T>> => {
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
      return {
        error: {
          status: fetchError.statusCode,
          data: fetchError.data,
          message: fetchError.message,
        } as ApiError,
      };
    }
  }

  return {
    callApi,
  }
};