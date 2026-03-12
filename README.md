# Instructions

- Clone this repo:
```bash
git clone <repo_url>
```
- Edit the `Dockerfile` and change the LLM model for Ollama on [line 52](https://github.com/intel0ut/ollama-openclaw-docker/blob/1575859fa0ecbfb4c6a132dae9ebef15124131fc/Dockerfile#L52). You can add additional lines to download extra models if you want.
- Edit the `openclaw.json` and edit the default model. Replace `glm-4.7-flash:latest` and `glm-4.7-flash` with your model name
- Copy `env.example` to `.env` on the same folder as `Dockerfile`, and set these variables:

  - `GEMINI_API_KEY`=*your gemini key for web search*
  - `OPENAI_API_KEY`=*your open API key for image gen*
  - `BOT_TOKEN`=*your telegram bot token. Send message to [@Botfather](https://t.me/botfather) on Telegram to create one*
  - `BOT_USER`=*your Telegram user ID*
- Run the docker build command below and wait for the build process to finish. It takes time, as it needs to download the model:
```bash
docker --debug build -t ollama-openclaw .
```
- Run this command to start the Container with GPU support, editing the local folder path if you want to mount a folder inside the container. Otherwise, remove the `--mount` option
```bash
docker run -d --name ollama-openclaw-v0.1 --gpus all --mount type=bind,src=<your local data folder>,dst=/home/ollama/.openclaw/workspace/data -p 11434:11434 -p 18789:18789 -p 18791:18791 ollama-openclaw:latest
```
- Go to Docker Desktop, and open a shell on the new container
- Run `openclaw dashboard --no-open` in the shell, copy the URL and open it in your browser
- Run `openclaw devices list` and copy the Request ID for the Pending entry
- Run `openclaw devices approve <device id>` to approve the connection.

Your Openclaw should be set now. Reload the Dashboard page or click <http://127.0.0.1:18789/>

