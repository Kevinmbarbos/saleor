# Dashboard com suporte a português (PT-BR)
FROM ghcr.io/saleor/saleor-dashboard:3.22

# Mudar LOCALE_CODE para português (PT_BR)
RUN sed -i 's/LOCALE_CODE: "EN"/LOCALE_CODE: "PT_BR"/' /app/dashboard/index.html

# Expor porta
EXPOSE 80
