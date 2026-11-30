import FlashMessage from '~/components/common/FlashMessage.vue';
import { describe, test, expect, beforeAll } from 'vitest';
import { FlashMessageTypes, useFlashMessage } from '~/composables/useFlashMessage';
import { mountSuspended } from '@nuxt/test-utils/runtime'

describe('useFlashMessage', () => {
  let flash: ReturnType<typeof useFlashMessage>;
  let component: ReturnType<typeof mountSuspended>;

  beforeAll(async () => {
    component = await mountSuspended(FlashMessage);
    flash = useFlashMessage();
  });

  test('showFlashMessage', async() => {
    const { getFlashMessageStatus, showFlashMessage, clearFlashMessage } = flash;
    const { flashMessage, flashType, flashVisible } = getFlashMessageStatus();
    showFlashMessage('Test message', FlashMessageTypes.INFO);
    expect(flashMessage.value).toBe('Test message');
    expect(flashType.value).toBe(FlashMessageTypes.INFO);
    expect(flashVisible.value).toBeTruthy();
    await nextTick();
    expect(component.text()).toMatchInlineSnapshot('"Test message"');
    clearFlashMessage();
    await nextTick();
    expect(flashMessage.value).toBeUndefined();
    expect(flashType.value).toBeUndefined();
    expect(flashVisible.value).toBeFalsy();
    expect(component.text()).toMatchInlineSnapshot('""');
  });
});