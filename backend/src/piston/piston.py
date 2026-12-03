import asyncio
import os

import httpx
from pydantic import BaseModel, Field

PISTON_EXECUTE_URL = "https://emkc.org/api/v2/piston/execute/"


class PistonStage(BaseModel):
    stdout: str | None = None
    stdrr: str | None = Field(default=None, validation_alias="stderr")
    output: str | None = None
    code: int | None = None
    signal: str | None = None


class PistonOutput(BaseModel):
    error: str | None = None
    run_stage: PistonStage | None = Field(default=None, validation_alias="run")
    language: str
    compile_stage: PistonStage | None = Field(default=None, validation_alias="compile")


class PistonWrapper:
    client: httpx.AsyncClient | None = None

    async def initialize(self):
        if api_key := os.getenv("PISTON_API_KEY"):
            self.client = httpx.AsyncClient(headers={"Authorization": api_key}, timeout=20.0)

    async def cleanup(self):
        if self.client is not None:
            await self.client.aclose()
            self.client = None

    async def test_code(self, language: str, code: str) -> PistonOutput:
        if self.client is None:
            return PistonOutput(error="Code execution requires a configured Piston API key.", language=language)

        payload = {
            "language": language,
            "version": "*",
            "files": [{"name": "", "content": code}],
        }
        try:
            response = await self.client.post(PISTON_EXECUTE_URL, json=payload)
            if response.status_code == 429:
                # The hosted service spaces executions 200 ms apart.
                await asyncio.sleep(0.25)
                response = await self.client.post(PISTON_EXECUTE_URL, json=payload)
            if response.status_code == 429:
                return PistonOutput(error="Code execution is rate limited. Try again shortly.", language=language)
            if response.status_code == 400:
                return PistonOutput(error=response.json().get("message") or "Piston rejected the request.", language=language)
            response.raise_for_status()
            return PistonOutput.model_validate(response.json())
        except (httpx.HTTPError, ValueError):
            return PistonOutput(error="Code execution is unavailable. Check the Piston configuration and try again.", language=language)


piston = PistonWrapper()
