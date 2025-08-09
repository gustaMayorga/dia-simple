from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker
from main import app, get_db
from ..models import Base, User, Role
from auth import get_password_hash

SQLALCHEMY_DATABASE_URL = "sqlite:///./test.db"
engine = create_engine(SQLALCHEMY_DATABASE_URL, connect_args={"check_same_thread": False})
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)

Base.metadata.create_all(bind=engine)

def override_get_db():
    try:
        db = TestingSessionLocal()
        yield db
    finally:
        db.close()

app.dependency_overrides[get_db] = override_get_db

client = TestClient(app)

def setup_database():
    db = TestingSessionLocal()
    # Clean up the database before each test
    Base.metadata.drop_all(bind=engine)
    Base.metadata.create_all(bind=engine)
    
    # Create a test role
    test_role = Role(name="user")
    db.add(test_role)
    db.commit()
    db.refresh(test_role)

    # Create a test user
    test_user = User(
        email="test@example.com",
        hashed_password=get_password_hash("testpassword"),
        is_active=True,
        role_id=test_role.id
    )
    db.add(test_user)
    db.commit()
    db.refresh(test_user)
    
    db.close()

def test_login_for_access_token():
    setup_database()
    response = client.post("/token", data={"username": "test@example.com", "password": "testpassword"})
    assert response.status_code == 200, response.text
    data = response.json()
    assert "access_token" in data
    assert data["token_type"] == "bearer"