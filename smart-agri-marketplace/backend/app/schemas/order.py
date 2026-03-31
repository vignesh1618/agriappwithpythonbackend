from pydantic import BaseModel
from datetime import datetime
from typing import Optional

class OrderBase(BaseModel):
    product_id: int
    quantity: int

class OrderCreate(OrderBase):
    pass

class OrderResponse(OrderBase):
    id: int
    buyer_id: int
    total_price: float
    status: str
    created_at: datetime

    class Config:
        # Comma-va thookiyaachu. Ippo mapping pakka-va nadakkum.
        from_attributes = True