export enum FlashMessageTypes {
  SUCCESS = 'success',
  INFO = 'info',
  WARNING = 'warning',
  ERROR = 'error',
};
export const useFlashMessage = () => {
  type FlashType = FlashMessageTypes.SUCCESS | FlashMessageTypes.INFO | FlashMessageTypes.WARNING | FlashMessageTypes.ERROR;
  const flashMessage = useState<string | undefined>('flash.message', () => undefined);
  const flashType = useState<FlashType | undefined>('flash.type', () => undefined);
  const flashVisible = useState<boolean>('flash.visible', () => false);

  const showFlashMessage = (fMessage: string, fType: FlashType, timeoutInSeconds: number = 0) => {
    flashMessage.value = fMessage;
    flashType.value = fType;
    flashVisible.value = true;

    if (timeoutInSeconds > 0) {
      setTimeout(() => {
        clearFlashMessage();
      }, timeoutInSeconds * 1000);
    }
  };

  const clearFlashMessage = () => {
    flashVisible.value = false;
    flashMessage.value = undefined;
    flashType.value = undefined;
  }

  return {
    flashMessage,
    flashType,
    flashVisible,
    showFlashMessage,
    clearFlashMessage,
  }
};