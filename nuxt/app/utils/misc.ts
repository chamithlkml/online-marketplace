import { useFlashMessage, FlashMessageTypes } from "~/composables/useFlashMessage";
import type { ApiError } from "~/types/apiResponse";

const { showFlashMessage } = useFlashMessage();

export const showErrorMessage = (message: string)=> {
  showFlashMessage(message, FlashMessageTypes.ERROR);
}

export const showSuccessMessage = (message: string)=> {
  showFlashMessage(message, FlashMessageTypes.SUCCESS, 10);
}

export const showWarningMessage = (message: string)=> {
  showFlashMessage(message, FlashMessageTypes.WARNING, 10);
}

export const showErrorAndRedirect = async(message: string, path: string) => {
  showErrorMessage(message);

  return await navigateTo(path);
}

export const showApiError = (error: ApiError) => {
  function getStringMessage(message: string | string[]){
    return Array.isArray(message) ? message.join(',') : message;
  }
  const errorMessage = getStringMessage(error.data?.errors ?? error.message);
  showErrorMessage(errorMessage);
}