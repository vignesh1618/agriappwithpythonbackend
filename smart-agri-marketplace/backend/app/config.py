from pydantic_settings import BaseSettings

class Settings(BaseSettings):
    # Inga direct-aa values-ai koduppom (Hardcoding)
    # .env file-ai idhu ippo thedaadhu
    database_url: str = "postgresql://postgres:vicky1618@localhost:5432/agri_marketplace"
    secret_key: str = "4b8f9e2d3c1a5b67890def1234567890abcdef1234567890"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 1440

    class Config:
        extra = "ignore"

settings = Settings() # Direct-aa settings object-ai create pannidalaam