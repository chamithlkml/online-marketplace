import { useApi } from "~/composables/useApi";
import type { ApiResponse } from '~/types/apiResponse';

export const useAuthentication = <UserType>(role: string, apiPathPrefix: string) => {
  const { callApi } = useApi();
  const currentUserKey = `current-${role}`;
  // Shared per request (SSR-safe) and transferred to the client in the payload. null = signed out.
  const currentUser = useState<UserType | null>(currentUserKey, () => null);

  const createUser = async(firstName: string, lastName: string, email: string, password: string): Promise<ApiResponse<UserType>> => {
    const requestBody = {
      [role]: {
        first_name: firstName,
        last_name: lastName,
        email: email,
        password: password
      }
    };
    const response = await callApi<UserType>(`/${apiPathPrefix}`, 'POST', {}, requestBody);
    if (response.data) currentUser.value = response.data;
    return response;
  }

  const getUser = async(): Promise<ApiResponse<UserType>> =>{
    const response = await callApi<UserType>(`/${apiPathPrefix}/me`, 'GET');
    currentUser.value = response.data ?? null;
    return response;
  }

  const loginUser = async(email: string, password: string): Promise<ApiResponse<UserType>> => {
    const requestBody = {
      [role]: {
        email,
        password
      }
    };

    const response = await callApi<UserType>(`/${apiPathPrefix}/sign_in`, 'POST', {}, requestBody);
    if (response.data) currentUser.value = response.data;
    return response;
  };

  const logoutUser = async() => {
    const response = await callApi(`/${apiPathPrefix}/sign_out`, 'DELETE');
    // The auth cookie is deleted even when Rails responds 401, so always clear local state.
    currentUser.value = null;
    return response;
  }

  // Fetch the current user once per page load (on SSR; skipped during hydration).
  const fetchCurrentUser = () => callOnce(currentUserKey, getUser);

  return {
    currentUser,
    createUser,
    getUser,
    loginUser,
    logoutUser,
    fetchCurrentUser,
  }
};
