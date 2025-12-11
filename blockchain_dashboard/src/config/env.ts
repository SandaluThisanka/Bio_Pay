export const getEnv = () => {
  // Runtime env (production)
  const runtimeEnv = (window as any).__env__;

  return {
    RPC_URL:
      runtimeEnv?.VITE_RPC_URL || import.meta.env.VITE_RPC_URL || "",
    CONTRACT_ADDRESS:
      runtimeEnv?.VITE_CONTRACT_ADDRESS ||
      import.meta.env.VITE_CONTRACT_ADDRESS ||
      "",
  };
};
