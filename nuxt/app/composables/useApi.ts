import type { FetchError } from 'ofetch'
import type { SerializableObject, ApiResponse, ErrorResponse, ApiError, RequestMethod } from '~/types/apiResponse'; 
import useBaseUrl from "~/composables/useBaseUrl";


export const useApi = () => {
  const { baseUrl } = useBaseUrl();

  const callApi = async<T extends SerializableObject>(path: string, method: RequestMethod, extraHeaders: { [key: string]: string } = {}, payload: unknown = {}): Promise<ApiResponse<T>> => {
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
      return { data: data as T };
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