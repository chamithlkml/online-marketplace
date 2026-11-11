<script setup lang="ts">
import type { SignInParams } from '~/types/forms';
import type { Vendor, ApiResponse } from '~/types/apiResponse';
import { useAuthentication } from '~/composables/useAuthentication';
import { useFlashMessage, FlashMessageTypes } from '~/composables/useFlashMessage';
import SignIn from '~/components/auth/SignIn.vue';

const formDisabled = ref(false);
const loginVendor = async(values: SignInParams) => {
  const { loginUser } = useAuthentication<Vendor>('vendor', 'vendors');
  type VendorResponse = ApiResponse<Vendor>;
  const { data, error }: VendorResponse = await loginUser(values.email, values.password);
  
  if (error) {
    const { showFlashMessage } = useFlashMessage();
    const errorMessage = error.data?.errors ?? error.message;
    showFlashMessage(errorMessage, FlashMessageTypes.ERROR);
    formDisabled.value = false;
  } else if (data) {
    return await navigateTo('/vendors/dashboard');
  }
};

</script>
<template>
<div class="d-flex justify-center mt-6" width="100%">
  <div class="w-50">
      <SignIn v-model:form-disabled="formDisabled" @submit="loginVendor" />
  </div>
</div>
</template>