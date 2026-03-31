from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from fastapi.security import OAuth2PasswordRequestForm
from passlib.context import CryptContext
from ..database import get_db
from ..models.user import User
from ..schemas.user import UserCreate, UserResponse
from .. import oauth2

# Router initialization
router = APIRouter(tags=["Authentication"])

pwd_context = CryptContext(schemes=["pbkdf2_sha256"], deprecated="auto")

@router.post("/register", response_model=UserResponse)
def register(user_data: UserCreate, db: Session = Depends(get_db)):
    # 1. Email duplication check
    existing_user = db.query(User).filter(User.email == user_data.email).first()
    if existing_user:
        raise HTTPException(status_code=400, detail="Email already registered")
    
    # 2. Phone duplication check
    existing_phone = db.query(User).filter(User.phone == user_data.phone).first()
    if existing_phone:
        raise HTTPException(status_code=400, detail="Phone number already registered")
    
    # 3. Password Hashing
    hashed_pwd = pwd_context.hash(user_data.password)
    
    # 4. New User Creation with dynamic role (farmer/customer)
    new_user = User(
        name=user_data.name, 
        email=user_data.email, 
        phone=user_data.phone, 
        password=hashed_pwd, 
        role=user_data.role 
    )
    db.add(new_user)
    db.commit()
    db.refresh(new_user)
    return new_user

@router.post("/login")
def login(user_credentials: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    # OAuth2 standard: username field holds the email
    user = db.query(User).filter(User.email == user_credentials.username).first()

    if not user:
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Invalid Credentials")

    if not pwd_context.verify(user_credentials.password, user.password):
        raise HTTPException(status_code=status.HTTP_403_FORBIDDEN, detail="Invalid Credentials")

    # Access Token creation with user_id
    access_token = oauth2.create_access_token(data={"user_id": user.id})
    return {"access_token": access_token, "token_type": "bearer"}

# --- FIXED: Drawer Profile fetch logic (Line 59 Fix) ---
@router.get("/me", response_model=UserResponse)
def get_current_user_profile(
    db: Session = Depends(get_db), 
    current_user_id: int = Depends(oauth2.get_current_user) # Inga '3' maari ID varum
):
    """
    Indha endpoint Flutter app Drawer-la username, email, matrum 
    role-ah fetch panna use aagum.
    """
    # ID-ah vachu user object-ah fetch panna thaan ResponseValidationError varaathu
    user = db.query(User).filter(User.id == current_user_id).first()
    
    if not user:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, 
            detail="User not found"
        )
        
    return user # Ippo full object return aagum