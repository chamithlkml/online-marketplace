<template>
<div class="d-flex justify-center mt-6" width="100%">
  <div class="w-50">
    <v-form class="v-container" :disabled="formDisabled" @submit.prevent="submit">
      <v-text-field v-model="name.value.value" :error-messages="name.errorMessage.value" label="Name" />  
      <div class="d-flex ga-5">
        <v-btn type="submit" :loading="formDisabled">Submit</v-btn>
        <v-btn to="/vendors/shops">Cancel</v-btn>
      </div>
    </v-form>
  </div>
</div>
</template>

<script setup lang="ts">
import { useField, useForm } from 'vee-validate';
import { useShops } from '~/composables/useShops';
import type { Shop, ApiResponse } from '~/types/apiResponse';
import { useFlashMessage, FlashMessageTypes } from '~/composables/useFlashMessage';
import { showApiError } from '~/utils/misc';

const { handleSubmit } = useForm({
  validationSchema: {
    name(value: string) {
      if (value) return true;

      return 'Name is required';
    },
  }
});
const name = useField('name');
const formDisabled = defineModel<boolean>('formDisabled', { required: true });

const submit = handleSubmit(async(values) => {
  formDisabled.value = true;
  type ShopResponse = ApiResponse<Shop>;

  const { createShop } = useShops();

  const { data: shop, error }: ShopResponse = await createShop(values.name);

  const { showFlashMessage } = useFlashMessage();

  if(error){
    showApiError(error);
    formDisabled.value = false;
  } else if (shop) {
    showFlashMessage("Shop created successfully!", FlashMessageTypes.SUCCESS, 10);
    return await navigateTo('/vendors/shops');
  } else {
    showFlashMessage("Unexpected error occurred. Please try again.", FlashMessageTypes.ERROR, 10);
  }
})
</script>
