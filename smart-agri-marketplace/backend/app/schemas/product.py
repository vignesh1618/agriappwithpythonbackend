from pydantic import BaseModel
from typing import Optional

# 1. Product Create pannumbodhu Flutter-la irundhu vara vendiya data
class ProductCreate(BaseModel):
    name: str
    price: float
    category: str
    stock_quantity: float = 10.0 # Default-aa 10kg sethukkalaam
    farmer_id: int

# 2. Database-la irundhu product fetch pannumbodhu varra response
class ProductResponse(ProductCreate):
    id: int

    class Config:
        from_attributes = True