import { useApi } from "~/composables/useApi";
import type { ApiResponse } from '~/types/apiResponse';

export const useAuthentication = <UserType>(role: string, apiPathPrefix: string) => {
  const { callApi } = useApi(role);

  const createUser = async(firstName: string, lastName: string, email: string, password: string): Promise<ApiResponse<UserType>> => {
    const requestBody = {
      [role]: {
        first_name: firstName,
        last_name: lastName,
        email: email,
        password: password
      }
    };
    return await callApi<UserType>(`/${apiPathPrefix}`, 'POST', {}, requestBody);
  }

  const getUser = async(): Promise<ApiResponse<UserType>> =>{
    return await callApi<UserType>(`/${apiPathPrefix}/me`, 'GET');
  }

  return {
    createUser,
    getUser
  }
};