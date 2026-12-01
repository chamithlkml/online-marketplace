export enum FlashMessageTypes {
  SUCCESS = 'success',
  INFO = 'info',
  WARNING = 'warning',
  ERROR = 'error',
};

type FlashType = FlashMessageTypes.SUCCESS | FlashMessageTypes.INFO | FlashMessageTypes.WARNING | FlashMessageTypes.ERROR;

export const useFlashMessage = () => {

  const getFlashMessageStatus = () => {
    const flashMessage = useState<string | undefined>('flash.message', () => undefined);
    const flashType = useState<FlashType | undefined>('flash.type', () => undefined);
    const flashVisible = useState<boolean>('flash.visible', () => false);

    return {
      flashMessage,
      flashType,
      flashVisible,
    }
  }

  const showFlashMessage = (fMessage: string, fType: FlashType, timeoutInSeconds: number = 0) => {
    const { flashMessage, flashType, flashVisible } = getFlashMessageStatus();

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
    const { flashMessage, flashType, flashVisible } = getFlashMessageStatus();

    flashVisible.value = false;
    flashMessage.value = undefined;
    flashType.value = undefined;
  }

  return {
    getFlashMessageStatus,
    showFlashMessage,
    clearFlashMessage,
  }
};