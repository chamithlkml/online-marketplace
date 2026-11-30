<script setup lang="ts">
import type { ShopEditParams } from '~/types/forms';
import { useField, useForm } from 'vee-validate';
import { object as zodObject, string as zodString, enum as zodEnum } from 'zod';
import { toTypedSchema } from '@vee-validate/zod';

const { name: existingName, status: existingStatus } = defineProps<{
  name: ShopEditParams["name"],
  status: ShopEditParams["status"]
}>();

const { handleSubmit } = useForm({
  validationSchema: toTypedSchema(
    zodObject({
      name: zodString().min(1, 'required'),
      status: zodEnum(["pending", "active", "disabled"])
    })
  ),
  initialValues: {
    name: existingName,
    status: existingStatus
  }
});

const name = useField<ShopEditParams["name"]>('name');
const status = useField<ShopEditParams["status"]>('status');

const formDisabled = defineModel<boolean>('formDisabled', { required: true });

const emit = defineEmits<{
  (e: 'submit', values: ShopEditParams ): void
  (e: 'cancel'): void
}>()

const submit = handleSubmit(async(values) => {
  formDisabled.value = true;
  emit('submit', values as ShopEditParams);
})

const cancel = async() => {
  emit('cancel');
};

const statusItems = computed(() => [
  { title: "Pending", value: "pending" },
  { title: "Active", value: "active" },
  { title: "Disabled", value: "disabled" }
]);
</script>

<template>
<v-form class="v-container" :disabled="formDisabled" @submit.prevent="submit">
  <v-text-field v-model="name.value.value" :error-messages="name.errorMessage.value" type="text" label="Name" />
  <v-select v-model="status.value.value" :error-messages="status.errorMessage.value" :items="statusItems" label="Status" />
  <div class="d-flex ga-6">
    <v-btn type="submit" :loading="formDisabled">Submit</v-btn>
    <v-btn @click.once="cancel">Cancel</v-btn>
  </div>
</v-form>
</template>
