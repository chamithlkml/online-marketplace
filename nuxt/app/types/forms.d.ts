import type { Shop, Product } from '~/types/apiResponse';
export interface SignUpParams {
  firstName: string;
  lastName: string;
  email: string;
  password: string;
  passwordConfirmation: string;
};

export interface SignInParams {
  email: string;
  password: string;
};

export interface ShopEditParams {
  name: Shop["name"];
  status: Shop["status"];
};

export interface ProductCreateParams {
  category_id: Product["category_id"];
  title: Product["title"];
  description?: string;
};
