// https://nuxt.com/docs/api/configuration/nuxt-config
export default defineNuxtConfig({
  modules: [
    'vuetify-nuxt-module',
    '@nuxt/eslint',
    ['@vee-validate/nuxt', {
      autoImports: true,
    }],
    '@nuxt/test-utils/module',
  ],
  vuetify: {
    moduleOptions: {
      prefixComposables: true,
      /* module specific options */
    },
    vuetifyOptions: {
      theme: {
        defaultTheme: 'light',
      },
    }
  },
  compatibilityDate: '2025-07-15',
  devtools: { enabled: true },
  typescript: {
    typeCheck: 'build',
  },
  runtimeConfig: {
    public: {
      baseUrl: '',
      internalBaseUrl: '',
    }
  },
  devServer: {
    host: '0.0.0.0',
    port: 8000,
  },
  routeRules: {
    '/vendors/**': { appLayout: 'vendor' },
  },
})
