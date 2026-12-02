<script setup lang="ts">
import type { SignInParams } from '~/types/forms';
import type { Vendor, ApiResponse } from '~/types/apiResponse';
import { useAuthentication } from '~/composables/useAuthentication';
import { showApiError, showWarningMessage } from '~/utils/misc';
import { UNAUTHORIZED_MESSAGE, safeRedirectPath } from '~/utils/authRedirect';
import SignIn from '~/components/auth/SignIn.vue';

const route = useRoute();

// useApi sends here with ?unauthorized=1 after a 401 (see useApi.ts).
// onMounted (client only): the flash auto-clears with a setTimeout, which must not run on the server.
onMounted(() => {
  if (route.query.unauthorized) {
    showWarningMessage(UNAUTHORIZED_MESSAGE);
  }
});

const formDisabled = ref(false);
const loginVendor = async(values: SignInParams) => {
  const { loginUser } = useAuthentication<Vendor>('vendor', 'vendors');
  type VendorResponse = ApiResponse<Vendor>;
  const { data, error }: VendorResponse = await loginUser(values.email, values.password);

  if (error) {
    showApiError(error);
    formDisabled.value = false;
  } else if (data) {
    return await navigateTo(safeRedirectPath(route.query.redirect, '/vendors/dashboard'));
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
