import { useApi } from "~/composables/useApi";

export const useAuthentication = <T>(role: string, apiPathPrefix: string) => {
  const { callApi } = useApi(role);

  const createUser = async(firstName: string, lastName: string, email: string, password: string) => {
    const requestBody = {
      vendor: {
        first_name: firstName,
        last_name: lastName,
        email: email,
        password: password
      }
    };
    return await callApi<T>(`/${apiPathPrefix}`, 'POST', {}, requestBody);
  }

  return {
    createUser
  }
};