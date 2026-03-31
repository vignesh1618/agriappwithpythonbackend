from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .database import engine, Base
from .models import user, product, order 
from .routers import auth, products, orders 

# --- DATABASE TABLE CREATION ---
# Idhu User, Product, Order tables-ah automatic-aa create pannum
Base.metadata.create_all(bind=engine) 

app = FastAPI(
    title="Smart Agri Marketplace",
    description="Backend for Farmer-Customer Marketplace with Role-based Access",
    version="1.0.0"
)

# --- CORS MIDDLEWARE (FIXED FOR LAPTOP WEB & MOBILE) ---
app.add_middleware(
    CORSMiddleware,
    # allow_origins=["*"] kuduthurukkom so Mobile/Web connection block aagaadhu
    allow_origins=["*"], 
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# --- ROUTERS REGISTRATION ---
# Router file-kulla prefix illama, inga prefix kuduppathu thaan best practice
app.include_router(auth.router, prefix="/auth", tags=["Authentication"])
app.include_router(products.router, prefix="/products", tags=["Products"])
app.include_router(orders.router, prefix="/orders", tags=["Orders"]) 

@app.get("/")
def root():
    return {
        "status": "Online",
        "message": "Smart Agri Marketplace API is running",
        "docs": "/docs" # Browser-la check panna idhu vasathiyaa irukkum
    }