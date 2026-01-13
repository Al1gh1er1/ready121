# clean base image containing only comfyui, comfy-cli and comfyui-manager
FROM runpod/worker-comfyui:5.5.1-base

# 1. Установка кастомных нод (первым шагом для кэширования)
# install custom nodes into comfyui (first node with --mode remote to fetch updated cache)
RUN comfy node install --exit-on-fail ComfyUI-GGUF@1.1.10 --mode remote
RUN comfy node install --exit-on-fail comfyui-note@latest --mode remote

# 2. Скачивание всех моделей в ОДНОМ RUN команде
# Это самый важный момент для кэширования - если одна модель изменится,
# Docker пересоберёт только этот слой
RUN comfy model download \
    --url https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/vae/ae.safetensors \
    --relative-path models/vae \
    --filename ae.safetensors && \
    comfy model download \
    --url https://huggingface.co/jayn7/Z-Image-Turbo-GGUF/resolve/main/z_image_turbo-Q3_K_M.gguf \
    --relative-path models/unet \
    --filename z_image_turbo-Q3_K_M.gguf && \
    comfy model download \
    --url https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/diffusion_models/z_image_turbo_bf16.safetensors \
    --relative-path models/diffusion_models \
    --filename z_image_turbo_bf16.safetensors && \
    comfy model download \
    --url https://huggingface.co/Comfy-Org/z_image_turbo/resolve/main/split_files/text_encoders/clip_l.safetensors \
    --relative-path models/text_encoders \
    --filename clip_l.safetensors

# 3. Опциональная проверка скачанных моделей
