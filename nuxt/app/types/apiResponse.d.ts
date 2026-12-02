export type Vendor = {
  id: number;
  first_name: string;
  last_name: string;
  email: string;
};

export type Customer = {
  id: number;
  first_name: string;
  last_name: string;
  email: string;
};

export type Shop = {
  id: number;
  name: string;
  slug: string;
  status: "pending" | "active" | "disabled",
  average_rating: string;
  reviews_count: number;
};

export type Category = {
  id: number;
  category_id: number | null;   // parent category, null for a top-level one
  name: string;
  slug: string;
  position: number | null;
};

export type Product = {
  id: number;
  category_id: number;
  shop_id: number;
  title: string;
  description: string | null;
  status: "draft" | "active" | "archived";
  category_name: string;
  shop_name: string;
};

export type AuthorizationErrorResponse = {
  error: string;
};

export type ErrorResponse = {
  errors: string | string[];
}

export type SerializableValue = string | number | boolean | null;

export type SerializableArray = SerializableValue[] | SerializableObject[];

export type SerializableObject = Record<string, SerializableValue | SerializableArray | SerializableObject>;

export type RequestMethod = "GET" | "HEAD" | "PATCH" | "POST" | "PUT" | "DELETE";

export type CallApiOptions = {
  // When true (default), a 401 sends the user to the sign-in page of the current app area.
  // Set false for calls where 401 is an expected answer (current user lookup, sign in/up/out).
  redirectOnUnauthorized?: boolean;
};

export type ApiError = {
  status?: number;          // undefined on network errors (no response)
  data?: ErrorResponse;     // error body returned by the API, e.g. { errors: "..." }
  message: string;
  redirected?: boolean;     // true when useApi already sent the user to a sign-in page (401)
};

export type ApiResponse<T> = {
    data?: T;
    error?: ApiError;
};

export type Pagination = {
  page:  number;
  last: number;
  count: number;
  last_url: string;
};

export type PaginatedResponse<T> = {
  pagy: Pagination;
  data: T[];
};

export type PaginatedApiResponse<T> = {
  data?: PaginatedResponse<T>;
  error?: ApiError;
};