import { useApi } from '~/composables/useApi';
import type { Category, PaginatedApiResponse, PaginatedResponse } from "~/types/apiResponse";

// GET /categories is paginated (Pagy default 10, client_limit 100), so ask for the max in one page.
const CATEGORIES_QUERY = 'page[limit]=100&q[s]=name+asc';

export const useCategories = () => {
  const { callApi } = useApi();

  const getCategories = async(): Promise<PaginatedApiResponse<Category>> => {
    return await callApi<PaginatedResponse<Category>>(`/categories?${CATEGORIES_QUERY}`, "GET");
  };

  return {
    getCategories,
  };
};
