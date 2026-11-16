<script setup lang="ts">
import type { SignUpParams } from '~/types/forms';
import type { Vendor, ApiResponse } from '~/types/apiResponse';
import { useAuthentication } from '~/composables/useAuthentication';
import { useFlashMessage, FlashMessageTypes } from '~/composables/useFlashMessage';
import SignUp from '~/components/auth/SignUp.vue';
import { showApiError } from '~/utils/misc';

const formDisabled = ref(false);
const createVendor = async(values: SignUpParams) => {
  const { createUser } = useAuthentication<Vendor>('vendor', 'vendors');
  type VendorResponse = ApiResponse<Vendor>;
  const { data, error }: VendorResponse = await createUser(values.firstName, values.lastName, values.email, values.password);
  
  const { showFlashMessage } = useFlashMessage();

  if (error) {
    showApiError(error);
    formDisabled.value = false;
  } else if (data) {
    return await navigateTo('/vendors/dashboard');
  } else {
    showFlashMessage("Unexpected error occurred. Please try again.", FlashMessageTypes.ERROR, 10);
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