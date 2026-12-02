import { useFlashMessage, FlashMessageTypes } from "~/composables/useFlashMessage";
import type { ApiError } from "~/types/apiResponse";

// useFlashMessage() uses useState, which needs the Nuxt instance, so it is
// called inside each helper instead of once at module load.
export const showErrorMessage = (message: string)=> {
  useFlashMessage().showFlashMessage(message, FlashMessageTypes.ERROR);
}

export const showSuccessMessage = (message: string)=> {
  useFlashMessage().showFlashMessage(message, FlashMessageTypes.SUCCESS, 10);
}

export const showWarningMessage = (message: string)=> {
  useFlashMessage().showFlashMessage(message, FlashMessageTypes.WARNING, 10);
}

export const showErrorAndRedirect = async(message: string, path: string) => {
  showErrorMessage(message);

  return await navigateTo(path);
}

export const showApiError = (error: ApiError) => {
  // useApi already redirected to a sign-in page that shows its own warning; don't overwrite it.
  if (error.redirected) return;
  function getStringMessage(message: string | string[]){
    return Array.isArray(message) ? message.join(',') : message;
  }
  const errorMessage = getStringMessage(error.data?.errors ?? error.message);
  showErrorMessage(errorMessage);
}