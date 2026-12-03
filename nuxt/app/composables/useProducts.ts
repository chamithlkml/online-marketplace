import { useApi } from '~/composables/useApi';
import type { Product, ApiResponse } from "~/types/apiResponse";
import type { ProductCreateParams } from "~/types/forms";

export const useProducts = () => {
  const { callApi } = useApi();

  const createProduct = async(shopId: string | number, params: ProductCreateParams): Promise<ApiResponse<Product>> => {
    const payload = {
      product: {
        category_id: params.category_id,
        title: params.title,
        description: params.description ?? null,
      }
    };
    return await callApi<Product>(`/shops/${shopId}/products`, "POST", {}, payload);
  };

  return {
    createProduct,
  };
};
