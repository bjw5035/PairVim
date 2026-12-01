-- argocd 매니페스트 등 YAML 파일에도 자동완성·문법 검증이 되도록 yaml-language-server 를 붙인다.
-- schemaStore 는 파일 이름/경로로 "알려진" 스키마(k8s 코어 리소스 등)만 매칭해서 적용하므로,
-- 일반 YAML이나 커스텀 CRD만 쓰는 파일에는 가짜 경고를 내지 않는다(모르면 그냥 둠).
return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        yamlls = {
          settings = {
            yaml = {
              schemaStore = { enable = true, url = "https://www.schemastore.org/api/json/catalog.json" },
              validate = true,
              keyOrdering = false,
            },
          },
        },
      },
    },
  },
}
