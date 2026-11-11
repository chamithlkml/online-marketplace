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

export type AuthorizationErrorResponse = {
  error: string;
};

export type ErrorResponse = {
  errors: string;
}

export type SerializableValue = string | number | boolean | null;

export type SerializableArray = SerializableValue[] | SerializableObject[];

export type SerializableObject = Record<string, SerializableValue | SerializableArray | SerializableObject>;

export type RequestMethod = "GET" | "HEAD" | "PATCH" | "POST" | "PUT" | "DELETE";

export type ApiError = {
  status?: number;          // undefined on network errors (no response)
  data?: ErrorResponse;     // error body returned by the API, e.g. { errors: "..." }
  message: string;
};

export interface ApiResponse<T> {
    data?: T;
    error?: ApiError;
}