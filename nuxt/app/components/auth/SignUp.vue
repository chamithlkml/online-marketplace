<template>
  <v-form class="v-container" :disabled="formDisabled" @submit.prevent="submit">
    <v-text-field v-model="firstName.value.value" :error-messages="firstName.errorMessage.value" label="First Name" />
    <v-text-field v-model="lastName.value.value" :error-messages="lastName.errorMessage.value" label="Last Name" />
    <v-text-field v-model="email.value.value" :error-messages="email.errorMessage.value" type="email" label="Email" />
    <v-text-field v-model="password.value.value" :error-messages="password.errorMessage.value" type="password" label="Password" />
    <v-text-field v-model="passwordConfirmation.value.value" :error-messages="passwordConfirmation.errorMessage.value" type="password" label="Password Confirmation" />     
    <v-btn type="submit" :loading="formDisabled">Submit</v-btn>
  </v-form>
</template>

<script setup lang="ts">
import { useField, useForm } from 'vee-validate';
import type { SignUpParams } from '~/types/forms';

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
      if (value && value.length >= 6) return true;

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
const formDisabled = defineModel<boolean>('formDisabled', { required: true });

const emit = defineEmits<{
  (e: 'submit', values: SignUpParams ): void
}>()

const submit = handleSubmit(async(values) => {
  formDisabled.value = true;
  emit('submit', values as SignUpParams);
})
</script>
