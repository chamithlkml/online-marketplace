import type { Vendor } from "~/types/apiResponse";
import { useApi } from "~/composables/useApi";

export const useAuthentication = () => {
  const { callApi } = useApi();

  const createVendor = async(firstName: string, lastName: string, email: string, password: string) => {
    const requestBody = {
      vendor: {
        first_name: firstName,
        last_name: lastName,
        email: email,
        password: password
      }
    };
    return await callApi<Vendor>('/vendors', 'POST', {}, requestBody);
  }

  return {
    createVendor
  }
};