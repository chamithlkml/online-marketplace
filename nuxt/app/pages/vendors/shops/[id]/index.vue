<script setup lang="ts">
import type { Category, Shop } from "~/types/apiResponse";
import { useShops } from "~/composables/useShops";
import { useCategories } from "~/composables/useCategories";
import { useProducts } from "~/composables/useProducts";
import ViewShop from "~/components/common/vendors/shops/ViewShop.vue";
import EditShop from "~/components/common/vendors/shops/EditShop.vue";
import CreateProduct from "~/components/common/vendors/products/CreateProduct.vue";
import type { ProductCreateParams, ShopEditParams } from '~/types/forms';
import { showErrorAndRedirect, showApiError, showErrorMessage, showSuccessMessage } from "~/utils/misc";

const route = useRoute();

const { getShop, updateShop } = useShops();
const { getCategories } = useCategories();
const { createProduct } = useProducts();
const shopId = route.params.id as string;
const shop = ref<Shop | undefined>(undefined);
const action = ref<'view' | 'edit' | 'createProduct'>('view');
const formDisabled = ref(false);
const categories = ref<Category[]>([]);
const categoriesLoading = ref(false);

if (!shopId) {
  showErrorAndRedirect("Invalid URL", "/vendors/dashboard");
}

const { data: shopResponse, error: shopError } = await useAsyncData(`shop-${shopId}`, () => getShop(shopId));

if(shopError.value) {
  showErrorMessage(shopError.value.message);
}

watch(shopResponse, async(newShopResponse) => {
  if (newShopResponse) {
    const { data: shopData, error: apiError } = newShopResponse;

    if (apiError) {
      showApiError(apiError);
    } else if (shopData) {
      shop.value = shopData;
    } else {
      showErrorAndRedirect("Unexpected error", "/vendors/dashboard");
    }
  }
}, { immediate: true });

const handleUpdateShop = async(values: ShopEditParams) => {
  const { data, error } = await updateShop(shopId, values.name, values.status);

  if (data) {
    showSuccessMessage("Shop updated successfully");
    refreshNuxtData(`shop-${data.id}`);
    formDisabled.value = false;
    action.value = 'view';
  } else if (error) {
    showApiError(error);
    formDisabled.value = false;
  } else {
    showErrorAndRedirect("Unexpected error", "/vendors/dashboard");
  }
};

const editShop = () => {
  action.value = 'edit';
};

const cancelEditShop = () => {
  action.value = 'view';
};

// Categories are only needed by the product form, so load them when it opens (once per page visit).
const loadCategories = async() => {
  if (categories.value.length > 0) return;

  categoriesLoading.value = true;
  const { data, error } = await getCategories();
  categoriesLoading.value = false;

  if (error) {
    showApiError(error);
  } else if (data) {
    categories.value = data.data;
  }
};

const openCreateProduct = () => {
  formDisabled.value = false;
  action.value = 'createProduct';
  loadCategories();
};

const handleCreateProduct = async(values: ProductCreateParams) => {
  const { data, error } = await createProduct(shopId, values);

  formDisabled.value = false;
  if (data) {
    showSuccessMessage("Product created successfully");
    action.value = 'view';
  } else if (error) {
    showApiError(error);
  } else {
    showErrorAndRedirect("Unexpected error", "/vendors/dashboard");
  }
};

const cancelCreateProduct = () => {
  action.value = 'view';
};
</script>

<template>
  <div class="d-flex justify-center" width="100%">
    <div class="w-50">
      <div
        v-if="shop"
        class="text-title-large mt-4"
        data-testid="shop-header"
      >
        Shop: {{ shop.name }}
      </div>
      <div
        v-if="action == 'view' && shop"
        class="d-flex flex-column ga-6"
      >
        <ViewShop
          :name="shop.name"
          :status="shop.status"
          :average-rating="shop.average_rating"
          :reviews-count="shop.reviews_count"
        />
        <v-container class="d-flex ga-6">
          <v-btn data-testid="create-product-button" @click="openCreateProduct">Create a Product</v-btn>
          <v-btn :to="`/vendors/shops/${shop.id}/products`">Products</v-btn>
          <v-btn :to="`/vendors/shops`">Shops</v-btn>
          <v-btn @click="editShop">Edit</v-btn>
        </v-container>
      </div>
      <div
        v-else-if="action == 'edit' && shop"
      >
        <EditShop
          v-model:form-disabled="formDisabled"
          :name="shop.name"
          :status="shop.status"
          @submit="handleUpdateShop"
          @cancel="cancelEditShop"
        />
      </div>
      <div
        v-else-if="action == 'createProduct' && shop"
      >
        <CreateProduct
          v-model:form-disabled="formDisabled"
          :categories="categories"
          :categories-loading="categoriesLoading"
          @submit="handleCreateProduct"
          @cancel="cancelCreateProduct"
        />
      </div>
    </div>
  </div>
</template>
