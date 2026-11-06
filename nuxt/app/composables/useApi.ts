import type { FetchError } from 'ofetch'
import type { ErrorResponse } from '~/types/apiResponse';
import useBaseUrl from "~/composables/useBaseUrl";

export type RequestMethod = "GET" | "HEAD" | "PATCH" | "POST" | "PUT" | "DELETE";
export type ApiError = {
  status?: number;          // undefined on network errors (no response)
  data?: ErrorResponse;     // error body returned by the API, e.g. { errors: "..." }
  message: string;
};

export const useApi = () => {
  const { baseUrl } = useBaseUrl();

  const callApi = async(path: string, method: RequestMethod, extraHeaders: { [key: string]: string } = {}, payload: unknown = {}) => {
    try {
      const data = await $fetch(`${baseUrl.value}${path}`, {
        method,
        headers: {
          'Accept': 'application/json',
          ...extraHeaders
        },
        ...(["GET", "HEAD"].includes(method) ? {} : { body: payload as Record<string, unknown> }),
        credentials: 'include',
      });
      return { data, error: null as ApiError | null };
    } catch (err) {
      const fetchError = err as FetchError<ErrorResponse>;
      return {
        data: null,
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