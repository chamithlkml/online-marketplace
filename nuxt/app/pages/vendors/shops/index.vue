<template>
<div>
  <div class="text-title-large">Shops</div>
  <v-btn class="my-4" to="/vendors/shops/new">Create a new Shop</v-btn>
  <div class="mt-4">
    <v-data-table-server
      v-model:items-per-page="itemsPerPage"
      :headers="headers"
      :items="serverItems"
      :items-length="totalItems"
      :loading="loading"
      :search="search"
      :items-per-page-options="itemsPerPageOptions"
      item-value="name"
      @update:options="loadItems"
    >
      <template #[`item.name`]="{ item: { name, id } }">
        <NuxtLink :to="`/vendors/shops/${id}`">{{ name }}</NuxtLink>
      </template>
    </v-data-table-server>
  </div>
</div>
</template>

<script setup lang="ts">
import { useShops } from "~/composables/useShops";
import type { Shop } from "~/types/apiResponse";
import { showApiError } from "~/utils/misc";

const serverItems = ref<Shop[]>([]);
const totalItems = ref<number>(0);
const loading = ref<boolean>(true);
const search = ref<string>('');
const query = ref<string>("");
const itemsPerPage = ref(10);
const itemsPerPageOptions = computed(() => [10, 25, 50, 100].map(o => ({ title: o.toString(), value: o })))

const { getShops } = useShops();
const { data, error } = await useAsyncData('shops', () => getShops(query));

type SortByField = {
  key: string;
  order: string;
};

async function loadItems ({ page, itemsPerPage, sortBy }: { page: number, itemsPerPage: number, sortBy: Ref<SortByField[]> }) {
  loading.value = true;
  const sortByFields = unref(sortBy);
  const sortQuery = sortByFields.map(({key, order}) => `q[s][]=${encodeURIComponent(`${key} ${order}`)}`).join('&');
  query.value = `page[page]=${page}&page[limit]=${itemsPerPage}&${sortQuery}`;
  await refreshNuxtData(['shops']);
}

if(error.value) {
  console.error(error.value);
}

watch(data, async(newData) => {
  if( newData ) {
    const { data: shopsResponse, error: apiError } = newData;

    if (apiError) {
      loading.value = false;
      showApiError(apiError);
    } else if(shopsResponse) {
      loading.value = false;
      serverItems.value = shopsResponse.data;
      totalItems.value = shopsResponse.pagy.count
    }
  }
});

const headers = ref([
  {
    key: 'name',
    title: 'Name',
    sortable: true,
  },
  {
    key: 'status',
    title: 'Status',
    sortable: true,
  }
]);
</script>