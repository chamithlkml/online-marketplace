<script setup lang="ts">
import type { SignUpParams } from '~/types/forms';
import type { Vendor, ApiResponse } from '~/types/apiResponse';
import { useAuthentication } from '~/composables/useAuthentication';
import { useFlashMessage, FlashMessageTypes } from '~/composables/useFlashMessage';
import SignUp from '~/components/auth/SignUp.vue';

const formDisabled = ref(false);
const createVendor = async(values: SignUpParams) => {
  const { createUser } = useAuthentication<Vendor>('vendor', 'vendors');
  type VendorResponse = ApiResponse<Vendor>;
  const { data, error }: VendorResponse = await createUser(values.firstName, values.lastName, values.email, values.password);
  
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
      <SignUp v-model:form-disabled="formDisabled" @submit="createVendor" />
  </div>
</div>
</template>