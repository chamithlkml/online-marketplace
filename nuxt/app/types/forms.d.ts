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