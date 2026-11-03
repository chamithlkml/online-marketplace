import useBaseUrl from "~/composables/useBaseUrl";
import type { Vendor, ErrorResponse } from "~/types/apiResponse";

const useAuthentication = () => {
  const { baseUrl } = useBaseUrl();
  type VendorResponse = {
    error?: Error;
    data?: unknown
  };

  const getVendor = async(): Promise<VendorResponse> => {
    const { data, status, error } = await useFetch(`${ baseUrl.value }/vendors/me`, {
      headers: { 'Accept': 'application/json' }
    });
    
    if(error.value) {
      return {
        error: error.value as Error
      }
    } else {
      return {
        data: data.value
      }
    }
  }

  const createVendor = async(firstName: string, lastName: string, email: string, password: string) => {
    return await useFetch(`${ baseUrl.value }/vendors`, {
      body: {
        vendor: {
          first_name: firstName,
          last_name: lastName,
          email: email,
          password: password
        }
      }
    });
  }

  return {
    getVendor,
    createVendor
  }
};

export default useAuthentication;