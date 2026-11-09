import type { FetchError } from 'ofetch'
import type { ApiResponse, ErrorResponse, ApiError, RequestMethod } from '~/types/apiResponse'; 
import useBaseUrl from "~/composables/useBaseUrl";

export const useApi = (role: string) => {
  const { baseUrl } = useBaseUrl();
  const authToken = useCookie<string | null>(`${role}_auth_token`, { sameSite: 'lax', maxAge: 60 * 60 * 24 });

  const callApi = async<UserType>(path: string, method: RequestMethod, extraHeaders: { [key: string]: string } = {}, payload: unknown = {}, releaseToken: boolean = false): Promise<ApiResponse<UserType>> => {
    try {
      const response = await $fetch.raw(`${baseUrl.value}${path}`, {
        method,
        headers: {
          'Accept': 'application/json',
          ...(authToken.value ? { 'Authorization': authToken.value } : {}),
          ...extraHeaders
        },
        ...(["GET", "HEAD"].includes(method) ? {} : { body: payload as Record<string, unknown> }),
        credentials: 'include',
      });

      if (releaseToken) {
        authToken.value = null;
      } else {
        const newToken = response.headers.get('Authorization');
        if(newToken) authToken.value = newToken;
      }

      return { data: response._data as UserType };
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