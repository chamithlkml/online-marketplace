<template>
<div>
  <div class="text-title-large">Shops</div>
  <v-btn class="my-4" to="/vendors/shops/new">Create a new Shop</v-btn>
  <v-chip-group v-if="shopsResponse">
    <v-chip v-for="(shop, key) in shopsResponse.data" :key="key">{{ shop.name }}</v-chip>
  </v-chip-group>
</div>
</template>

<script setup lang="ts">
import { useFlashMessage } from "~/composables/useFlashMessage";
import { useShops } from "~/composables/useShops";
import type { PaginatedApiResponse, Shop } from "~/types/apiResponse";

const { getShops } = useShops();
const { data: shopsResponse, error }: PaginatedApiResponse<Shop> = await getShops();

if (error) {
  const { showApiError } = useFlashMessage();
  showApiError(error);
}
</script>