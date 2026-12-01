<script setup lang="ts">
import type { Shop } from '~/types/apiResponse';

const { name, status, averageRating, reviewsCount } = defineProps<{
  name: Shop["name"],
  status: Shop["status"],
  averageRating: Shop["average_rating"],
  reviewsCount: Shop["reviews_count"],
}>();
const statuses = [
  { value: 'pending', label: 'Pending' },
  { value: 'active', label: 'Active' },
  { value: 'disabled', label: 'Disabled' }
];
const statusLabel = computed(() => {
  return statuses.find((st) => st.value === status)?.label || 'Not Found'
})
</script>
<template>
  <div>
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
          <div class="text-center">{{ name }}</div>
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
          <div class="text-center">{{ statusLabel }}</div>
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
          <div class="text-center">{{ averageRating }}</div>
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
          <div class="text-center">{{ reviewsCount }}</div>
        </v-col>
      </v-row>
    </v-container>
  </div>
</template>