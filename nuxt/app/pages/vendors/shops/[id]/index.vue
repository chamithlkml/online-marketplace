<script setup lang="ts">
import type { Shop } from "~/types/apiResponse";
import { useShops } from "~/composables/useShops";
import { showErrorAndRedirect, showApiError } from "~/utils/misc";
const route = useRoute();

const { getShop } = useShops();
const shopId = route.params.id as string;
const shop = ref<Shop | undefined>(undefined);

onMounted(async() => {
if (!shopId) {
  showErrorAndRedirect("Invalid URL", "/vendors/dashboard");
}

const { data: shopData, error } = await getShop(shopId);

if (error) {
  showApiError(error);
} else if (shopData) {
  shop.value = shopData;
} else {
  showErrorAndRedirect("Unexpected error", "/vendors/dashboard");
}
});
</script>

<template>
  <div class="d-flex justify-center" width="100%">
    <div class="w-50">
      <div class="d-flex flex-column ga-6">
        <v-container>
          <v-row>
            <v-col
              cols="12"
              sm="6"
            >
              <div class="font-weight-bold text-left text-uppercase">Shop Name</div>
            </v-col>
            <v-col
              cols="12"
              sm="6"
            >
              <div class="text-center">{{ shop?.name }}</div>
            </v-col>
          </v-row>

          <v-row>
            <v-col
              cols="12"
              sm="6"
            >
              <div class="font-weight-bold text-left text-uppercase">Status</div>
            </v-col>
            <v-col
              cols="12"
              sm="6"
            >
              <div class="text-center">{{ shop?.status }}</div>
            </v-col>
          </v-row>

          <v-row>
            <v-col
              cols="12"
              sm="6"
            >
              <div class="font-weight-bold text-left text-uppercase">Average Rating</div>
            </v-col>
            <v-col
              cols="12"
              sm="6"
            >
              <div class="text-center">{{ shop?.average_rating }}</div>
            </v-col>
          </v-row>

          <v-row>
            <v-col
              cols="12"
              sm="6"
            >
              <div class="font-weight-bold text-left text-uppercase">Reviews Count</div>
            </v-col>
            <v-col
              cols="12"
              sm="6"
            >
              <div class="text-center">{{ shop?.reviews_count }}</div>
            </v-col>
          </v-row>
        </v-container>
        <v-container class="d-flex ga-6">
          <v-btn :to="`/vendors/shops/${shop?.id}/products`">Products</v-btn>
                    <v-btn :to="`/vendors/shops`">Shops</v-btn>
        </v-container>
      </div>
    </div>
  </div>
</template>
