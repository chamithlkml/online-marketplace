import { useApi } from '~/composables/useApi';
import type {
  Shop,
  ApiResponse,
  PaginatedApiResponse,
  PaginatedResponse,
} from "~/types/apiResponse";

export const useShops = () => {
  const { callApi } = useApi();

  const createShop = async(name: string): Promise<ApiResponse<Shop>> => {
    const payload = {
      shop: {
        name: name
      }
    };
    return await callApi<Shop>("/shops", "POST", {}, payload)
  };


  const getShops = async(queryString: Ref<string>): Promise<PaginatedApiResponse<Shop>> => {
    return await callApi<PaginatedResponse<Shop>>(`/shops?${ queryString.value }`, "GET");
  };

  const getShop = async(id: string): Promise<ApiResponse<Shop>> => {
    return await callApi<Shop>(`/shops/${id}`, "GET");
  };

  return {
    createShop,
    getShops,
    getShop
  }
};