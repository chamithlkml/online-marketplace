export type Vendor = {
  id: number;
  first_name: string;
  last_name: string;
  email: string;
};

export type AuthrorizationErrorResponse = {
  error: string;
};

export type ErrorResponse = {
  errors: string;
}