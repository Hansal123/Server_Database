
from fastapi import FastAPI, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from sqlalchemy import create_engine, text
from sqlalchemy.exc import IntegrityError
import bcrypt
from datetime import datetime, timedelta

app = FastAPI()
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  
    allow_credentials=True,
    allow_methods=["*"],  
    allow_headers=["*"],  
)
class UserLogin(BaseModel):
    name: str
    password: str
engine = create_engine("mysql+pymysql://root:hansal%401243@localhost:3306/registration")
@app.post("/api/register")
def register_user(user: UserLogin):
    try:
        hashed_password = bcrypt.hashpw(user.password.encode('utf-8'), bcrypt.gensalt()).decode('utf-8')
        with engine.connect() as connection:
            query = text("INSERT INTO Details (name, password) VALUES (:name, :password)")
            connection.execute(query, {"name": user.name, "password": hashed_password})
            connection.commit()
        return {"status": "success", "detail": "User registered successfully!"}
    except IntegrityError:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="Username already taken. Please choose another one."
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail="Internal server error")

@app.post("/api/login")
def login_user(user: UserLogin):
    try:
        current_time = datetime.utcnow()
        
        with engine.connect() as connection:
            query = text("SELECT name, password, failed_attempts, lockout_until FROM Details WHERE name = :name")
            result = connection.execute(query, {"name": user.name}).fetchone()
            
            if result is None:
                raise HTTPException(status_code=401, detail="Invalid username or password")
            
            db_name, db_password, failed_attempts, lockout_until = result
            
            if lockout_until and current_time < lockout_until:
                time_left = (lockout_until - current_time).seconds
                minutes_left = (time_left // 60) + 1
                raise HTTPException(
                    status_code=status.HTTP_403_FORBIDDEN,
                    detail=f"Too many failed attempts. Try again in {minutes_left} minute(s)."
                )
            
            password_bytes = user.password.encode('utf-8')
            hashed_bytes = db_password.encode('utf-8')
            
            if bcrypt.checkpw(password_bytes, hashed_bytes):
                reset_query = text("UPDATE Details SET failed_attempts = 0, lockout_until = NULL WHERE name = :name")
                connection.execute(reset_query, {"name": user.name})
                connection.commit()
                return {"status": "success", "username": db_name}
            else:
                new_attempts = failed_attempts + 1
                new_lockout = None
                
                if new_attempts >= 3:
                    new_lockout = current_time + timedelta(minutes=5)
                    new_attempts = 0
                    
                update_query = text("""
                    UPDATE Details 
                    SET failed_attempts = :attempts, lockout_until = :lockout 
                    WHERE name = :name
                """)
                connection.execute(update_query, {"attempts": new_attempts, "lockout": new_lockout, "name": user.name})
                connection.commit()
                
                if new_lockout:
                    raise HTTPException(
                        status_code=status.HTTP_403_FORBIDDEN, 
                        detail="Account locked due to 3 failed attempts. Try again in 5 minutes."
                    )
                else:
                    remaining = 3 - new_attempts
                    raise HTTPException(
                        status_code=401, 
                        detail=f"Invalid username or password. {remaining} attempt(s) remaining."
                    )
                
    except HTTPException as http_err:
        raise http_err
    except Exception as e:
        raise HTTPException(status_code=500, detail="Internal server error")