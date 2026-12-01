<script setup lang="ts">
import type { Shop } from "~/types/apiResponse";
import { useShops } from "~/composables/useShops";
import ViewShop from "~/components/common/vendors/shops/ViewShop.vue";
import EditShop from "~/components/common/vendors/shops/EditShop.vue";
import type { ShopEditParams } from '~/types/forms';
import { showErrorAndRedirect, showApiError, showErrorMessage, showSuccessMessage } from "~/utils/misc";

const route = useRoute();

const { getShop, updateShop } = useShops();
const shopId = route.params.id as string;
const shop = ref<Shop | undefined>(undefined);
const action = ref<'view' | 'edit' | 'delete'>('view');
const formDisabled = ref(false);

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
</script>

<template>
  <div class="d-flex justify-center" width="100%">
    <div class="w-50">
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
    </div>
  </div>
</template>
