<script setup lang="ts">
import type { Category } from '~/types/apiResponse';
import type { ProductCreateParams } from '~/types/forms';
import { useField, useForm } from 'vee-validate';
import { object as zodObject, string as zodString, number as zodNumber } from 'zod';
import { toTypedSchema } from '@vee-validate/zod';

const { categories, categoriesLoading = false } = defineProps<{
  categories: Category[],
  categoriesLoading?: boolean,
}>();

const { handleSubmit } = useForm({
  validationSchema: toTypedSchema(
    zodObject({
      category_id: zodNumber({ message: 'Category is required' }),
      title: zodString({ message: 'Title is required' }).trim().min(1, 'Title is required'),
      description: zodString().optional(),
    })
  ),
});

const categoryId = useField<ProductCreateParams["category_id"]>('category_id');
const title = useField<ProductCreateParams["title"]>('title');
const description = useField<ProductCreateParams["description"]>('description');

const formDisabled = defineModel<boolean>('formDisabled', { required: true });

const emit = defineEmits<{
  (e: 'submit', values: ProductCreateParams): void
  (e: 'cancel'): void
}>();

const submit = handleSubmit(async(values) => {
  formDisabled.value = true;
  emit('submit', values as ProductCreateParams);
});

const cancel = () => {
  emit('cancel');
};
</script>

<template>
<v-form class="v-container" :disabled="formDisabled" data-testid="create-product-form" @submit.prevent="submit">
  <v-autocomplete
    v-model="categoryId.value.value"
    :error-messages="categoryId.errorMessage.value"
    :items="categories"
    :loading="categoriesLoading"
    item-title="name"
    item-value="id"
    label="Category"
    data-testid="product-category-autocomplete"
  />
  <v-text-field
    v-model="title.value.value"
    :error-messages="title.errorMessage.value"
    type="text"
    label="Title"
    data-testid="product-title-input"
  />
  <v-textarea
    v-model="description.value.value"
    :error-messages="description.errorMessage.value"
    label="Description"
    data-testid="product-description-input"
  />
  <div class="d-flex ga-6">
    <v-btn type="submit" :loading="formDisabled" data-testid="create-product-submit">Submit</v-btn>
    <v-btn :disabled="formDisabled" data-testid="create-product-cancel" @click="cancel">Cancel</v-btn>
  </div>
</v-form>
</template>
