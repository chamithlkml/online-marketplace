<script setup lang="ts">
import { useField, useForm } from 'vee-validate';
import { createVendor } from '~/composables/useAuthentication';

const { handleSubmit, values } = useForm({
  validationSchema: {
    firstName(value: string) {
      if (value) return true;

      return 'First name is required';
    },
    lastName(value: string) {
      if (value) return true;

      return 'Last name is required';
    },
    email(value: string) {
      if (/^[a-z.-]+@[a-z.-]+\.[a-z]+$/i.test(value)) return true;

      return 'Must be a valid email address'
    },
    password(value: string) {
      if (value && value.length > 0) return true;

      return 'Password is required';
    },
    passwordConfirmation(value: string) {
      if (value && value === values.password) return true;

      return 'Passwords do not match'
    },
  }
});
const firstName = useField('firstName');
const lastName = useField('lastName');
const email = useField('email');
const password = useField('password');
const passwordConfirmation = useField('passwordConfirmation');
const formDisabled = ref(false);

const submit = handleSubmit(async(values) => {
  formDisabled.value = true;
  const { data, error }
});

</script>
<template>
<div class="d-flex justify-center mt-6" width="100%">
    <div class="d-flex flex-column ga-6">
      <div class="text-headline-medium">Create your Vendor account</div>
      <div class="d-flex flex-column ga-3">
        <v-form :disabled="formDisabled" @submit.prevent="submit">
          <v-text-field v-model="firstName.value.value" :error-messages="firstName.errorMessage.value" label="First Name" />
          <v-text-field v-model="lastName.value.value" :error-messages="lastName.errorMessage.value" label="Last Name" />
          <v-text-field v-model="email.value.value" :error-messages="email.errorMessage.value" label="Email" />
          <v-text-field v-model="password.value.value" :error-messages="password.errorMessage.value" label="Password" />
          <v-text-field v-model="passwordConfirmation.value.value" :error-messages="passwordConfirmation.errorMessage.value" label="Password Confirmation" />     
          <v-btn type="submit" :loading="formDisabled">Submit</v-btn>
        </v-form>
      </div>
    </div>
</div>
</template>