<template>
<v-form class="v-container" :disabled="formDisabled" @submit.prevent="submit">
  <v-text-field v-model="email.value.value" :error-messages="email.errorMessage.value" type="email" label="Email" />
  <v-text-field v-model="password.value.value" :error-messages="password.errorMessage.value" type="password" label="Password" />
  <v-btn type="submit" :loading="formDisabled">Submit</v-btn>
</v-form>
</template>

<script setup lang="ts">
import { useField, useForm } from 'vee-validate';
import type { SignInParams } from '~/types/forms';
import { object, string } from 'zod';
import { toTypedSchema } from '@vee-validate/zod';

const { handleSubmit } = useForm({
  validationSchema: toTypedSchema(
    object({
      email: string().email('not a valid email').min(1, 'required'),
      password: string().min(1, 'required')
    })
  )
});

const email = useField('email');
const password = useField('password');
const formDisabled = defineModel<boolean>('formDisabled', { required: true });

const emit = defineEmits<{
  (e: 'submit', values: SignInParams ): void
}>()

const submit = handleSubmit(async(values) => {
  formDisabled.value = true;
  emit('submit', values as SignInParams);
})
</script>