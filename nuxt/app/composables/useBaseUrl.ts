const useBaseUrl = () => {
  const { public: { baseUrl: publicBaseUrl, internalBaseUrl } } = useRuntimeConfig();
  const baseUrl = computed(() => import.meta.server ? internalBaseUrl : publicBaseUrl );

  return {
    baseUrl,
  };
};

export default useBaseUrl;