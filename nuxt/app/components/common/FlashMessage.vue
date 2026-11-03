<template>
<div>
  <v-alert
    v-if="flashVisible"
    :type="flashType"
    closable
    @click:close="clearFlashMessage"
  >
    {{ flashMessage }}
  </v-alert>
</div>
</template>

<script setup lang="ts">
const { flashMessage, flashType, flashVisible, clearFlashMessage } = useFlashMessage();
</script>