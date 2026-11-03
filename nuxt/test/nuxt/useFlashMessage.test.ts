import { describe, test, expect } from 'vitest';
import { FlashMessageTypes, useFlashMessage } from '~/composables/useFlashMessage';
import { mockNuxtImport } from '@nuxt/test-utils/runtime'

mockNuxtImport('useState', () => {
  return () => {
    return { value: 'mocked storage' }
  }
});

describe('useFlashMessage', () => {
  const { flashMessage, flashType, flashVisible, showFlashMessage, clearFlashMessage } = useFlashMessage();

  test('showFlashMessage', () => {
    showFlashMessage('Test message', FlashMessageTypes.INFO);
    expect(flashMessage.value).toBe('Test message');
    expect(flashType.value).toBe(FlashMessageTypes.INFO);
    expect(flashVisible.value).toBeTruthy();
    clearFlashMessage();
    expect(flashMessage.value).toBeUndefined();
    expect(flashVisible.value).toBeFalsy();
    expect(flashType.value).toBeUndefined();
  });

  test('showFlashMessage with timeout', () => {
    showFlashMessage('Test message timeout', FlashMessageTypes.ERROR, 5);
    expect(flashMessage.value).toBe('Test message timeout');
    expect(flashType.value).toBe(FlashMessageTypes.ERROR);
    expect(flashVisible.value).toBeTruthy();
    setTimeout(() => {
    expect(flashMessage.value).toBeUndefined();
    expect(flashVisible.value).toBeFalsy();
    expect(flashType.value).toBeUndefined();
    }, 5010);
  })
});