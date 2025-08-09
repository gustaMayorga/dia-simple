from fastapi import FastAPI, Depends, HTTPException, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy.orm import Session
from typing import List, Optional
from datetime import timedelta, date

import crud, models, schemas, auth, dependencies
from database import SessionLocal, engine, get_db
from sqlalchemy import text

# # Elimina todas las tablas existentes y las vuelve a crear.
# # ¡CUIDADO! ESTO BORRARÁ TODOS LOS DATOS EN LA BASE DE DATOS.
# # Ideal para desarrollo, pero debe ser eliminado en producción.
# print("Dropping all existing tables with CASCADE...")
# with engine.connect() as connection:
#     # Obtener todas las tablas existentes en el esquema público
#     result = connection.execute(text("SELECT tablename FROM pg_tables WHERE schemaname = 'public';"))
#     for row in result:
#         table_name = row[0]
#         print(f"Dropping table {table_name} CASCADE...")
#         connection.execute(text(f"DROP TABLE IF EXISTS {table_name} CASCADE;"))
#     connection.commit()
# print("All existing tables dropped successfully.")

# print("Creating new tables...")
models.Base.metadata.create_all(bind=engine)
# print("Tables recreated successfully.")

# Asegurarse de que exista un rol por defecto (ej. 'user')
with SessionLocal() as db:
    default_role = crud.get_role_by_name(db, name="user")
    if not default_role:
        print("Creating default 'user' role...")
        crud.create_role(db=db, role=schemas.RoleCreate(name="user"))
        print("Default 'user' role created.")

app = FastAPI()

# Configuración de CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Permite todos los orígenes (para desarrollo, restringir en producción)
    allow_credentials=True,
    allow_methods=["*"],  # Permite todos los métodos
    allow_headers=["*"],  # Permite todos los encabezados
)

@app.post("/token", response_model=schemas.Token)
async def login_for_access_token(form_data: OAuth2PasswordRequestForm = Depends(), db: Session = Depends(get_db)):
    user = auth.authenticate_user(db, form_data.username, form_data.password)
    if not user:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Incorrect username or password",
            headers={"WWW-Authenticate": "Bearer"},
        )
    access_token_expires = timedelta(minutes=dependencies.ACCESS_TOKEN_EXPIRE_MINUTES)
    access_token = dependencies.create_access_token(
        data={"sub": user.email}, expires_delta=access_token_expires
    )
    return {"access_token": access_token, "token_type": "bearer", "user_id": user.id}

@app.post("/users/", response_model=schemas.User, status_code=status.HTTP_201_CREATED)
def create_user(user: schemas.UserCreate, db: Session = Depends(get_db)):
    db_user = crud.get_user_by_email(db, email=user.email)
    if db_user:
        print(f"DEBUG: Attempted to register existing email: {user.email}")
        raise HTTPException(status_code=400, detail="Email already registered")

    # Si no se proporciona un role_id o es inválido, asignar el rol por defecto 'user'
    if user.role_id is None:
        default_role = crud.get_role_by_name(db, name="user")
        if not default_role:
            raise HTTPException(status_code=500, detail="Default 'user' role not found. Database initialization error.")
        user.role_id = default_role.id

    return crud.create_user(db=db, user=user)

@app.get("/users/", response_model=List[schemas.User])
def read_users(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    users = crud.get_users(db, skip=skip, limit=limit)
    return users

@app.get("/users/me", response_model=schemas.User)
async def read_users_me(current_user: schemas.User = Depends(dependencies.get_current_active_user)):
    return current_user

@app.post("/roles/", response_model=schemas.Role)
def create_role(role: schemas.RoleCreate, db: Session = Depends(get_db)):
    return crud.create_role(db=db, role=role)

@app.get("/roles/", response_model=List[schemas.Role])
def read_roles(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    roles = crud.get_roles(db, skip=skip, limit=limit)
    return roles

@app.post("/users/{user_id}/appointments/", response_model=schemas.Appointment)
def create_appointment_for_user(
    user_id: int, appointment: schemas.AppointmentCreate, db: Session = Depends(get_db)
):
    return crud.create_user_appointment(db=db, appointment=appointment, user_id=user_id)

@app.get("/users/{user_id}/appointments/", response_model=List[schemas.Appointment])
def read_appointments_for_user(
    user_id: int,
    skip: int = 0,
    limit: int = 100,
    title: Optional[str] = None,
    description: Optional[str] = None,
    date_start: Optional[str] = None,
    date_end: Optional[str] = None,
    client_id: Optional[int] = None,
    db: Session = Depends(get_db)
):
    appointments = crud.get_appointments_by_user(db, user_id=user_id, skip=skip, limit=limit, title=title, date_start=date_start, date_end=date_end, client_id=client_id)
    return appointments

@app.put("/users/{user_id}/appointments/{appointment_id}", response_model=schemas.Appointment)
def update_appointment_for_user(
    user_id: int, appointment_id: int, appointment: schemas.AppointmentCreate, db: Session = Depends(get_db)
):
    db_appointment = crud.update_appointment(db, appointment_id, appointment)
    if db_appointment is None:
        raise HTTPException(status_code=404, detail="Appointment not found")
    return db_appointment

@app.delete("/users/{user_id}/appointments/{appointment_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_appointment_for_user(user_id: int, appointment_id: int, db: Session = Depends(get_db)):
    db_appointment = crud.delete_appointment(db, appointment_id)
    if db_appointment is None:
        raise HTTPException(status_code=404, detail="Appointment not found")
    return {"ok": True}

# Rutas para Clientes
@app.get("/clients/", response_model=List[schemas.Client])
def read_clients(
    skip: int = 0,
    limit: int = 100,
    name: Optional[str] = None,
    email: Optional[str] = None,
    phone: Optional[str] = None,
    notes: Optional[str] = None,
    last_contact_date: Optional[date] = None,
    total_revenue: Optional[float] = None,
    db: Session = Depends(get_db)
):
    clients = crud.get_clients(db, skip=skip, limit=limit, name=name, email=email, phone=phone, notes=notes, last_contact_date=last_contact_date, total_revenue=total_revenue)
    return clients

@app.post("/clients/", response_model=schemas.Client, status_code=status.HTTP_201_CREATED)
def create_client(client: schemas.ClientCreate, db: Session = Depends(get_db)):
    return crud.create_client(db=db, client=client)

@app.put("/clients/{client_id}", response_model=schemas.Client)
def update_client(client_id: int, client: schemas.ClientCreate, db: Session = Depends(get_db)):
    db_client = crud.update_client(db, client_id, client)
    if db_client is None:
        raise HTTPException(status_code=404, detail="Client not found")
    return db_client

@app.delete("/clients/{client_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_client(client_id: int, db: Session = Depends(get_db)):
    db_client = crud.delete_client(db, client_id)
    if db_client is None:
        raise HTTPException(status_code=404, detail="Client not found")
    return {"ok": True}

@app.put("/clients/{client_id}/pipeline_stage", response_model=schemas.Client)
def update_client_pipeline_stage(
    client_id: int,
    pipeline_id: Optional[int] = None,
    stage_id: Optional[int] = None,
    db: Session = Depends(get_db)
):
    db_client = crud.update_client_pipeline_stage(db, client_id, pipeline_id, stage_id)
    if db_client is None:
        raise HTTPException(status_code=404, detail="Client not found")
    return db_client

@app.get("/clients/{client_id}/history", response_model=schemas.ClientHistory)
def read_client_history(
    client_id: int,
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db)
):
    history = crud.get_client_history(db, client_id=client_id, skip=skip, limit=limit)
    return {"events": history}

# Rutas para Tareas
@app.get("/tasks/", response_model=List[schemas.Task])
def read_tasks(
    skip: int = 0,
    limit: int = 100,
    is_completed: Optional[bool] = None,
    due_date_before: Optional[str] = None,
    client_id: Optional[int] = None,
    title: Optional[str] = None,
    description: Optional[str] = None,
    due_date_start: Optional[str] = None,
    due_date_end: Optional[str] = None,
    db: Session = Depends(get_db)
):
    tasks = crud.get_tasks(db, skip=skip, limit=limit, is_completed=is_completed, due_date_before=due_date_before, client_id=client_id, title=title, description=description, due_date_start=due_date_start, due_date_end=due_date_end)
    return tasks

@app.post("/tasks/", response_model=schemas.Task, status_code=status.HTTP_201_CREATED)
def create_task(task: schemas.TaskCreate, db: Session = Depends(get_db)):
    return crud.create_task(db=db, task=task)

@app.put("/tasks/{task_id}", response_model=schemas.Task)
def update_task(task_id: int, task: schemas.TaskCreate, db: Session = Depends(get_db)):
    db_task = crud.update_task(db, task_id, task)
    if db_task is None:
        raise HTTPException(status_code=404, detail="Task not found")
    return db_task

@app.delete("/tasks/{task_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_task(task_id: int, db: Session = Depends(get_db)):
    db_task = crud.delete_task(db, task_id)
    if db_task is None:
        raise HTTPException(status_code=404, detail="Task not found")
    return {"ok": True}

# Rutas para Ingresos
@app.post("/users/{user_id}/incomes/", response_model=schemas.Income, status_code=status.HTTP_201_CREATED)
def create_income_for_user(
    user_id: int, income: schemas.IncomeCreate, db: Session = Depends(get_db)
):
    return crud.create_user_income(db=db, income=income, user_id=user_id)

@app.put("/users/{user_id}/incomes/{income_id}", response_model=schemas.Income)
def update_income_for_user(
    user_id: int, income_id: int, income: schemas.IncomeCreate, db: Session = Depends(get_db)
):
    db_income = crud.update_income(db, income_id, income)
    if db_income is None:
        raise HTTPException(status_code=404, detail="Income not found")
    return db_income

@app.delete("/users/{user_id}/incomes/{income_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_income_for_user(user_id: int, income_id: int, db: Session = Depends(get_db)):
    db_income = crud.delete_income(db, income_id)
    if db_income is None:
        raise HTTPException(status_code=404, detail="Income not found")
    return {"ok": True}

@app.get("/users/{user_id}/incomes/", response_model=List[schemas.Income])
def read_incomes_for_user(
    user_id: int,
    skip: int = 0,
    limit: int = 100,
    status: Optional[str] = None,
    due_date_before: Optional[str] = None,
    client_id: Optional[int] = None,
    description: Optional[str] = None,
    date_start: Optional[str] = None,
    date_end: Optional[str] = None,
    db: Session = Depends(get_db)
):
    incomes = crud.get_incomes(db, user_id=user_id, skip=skip, limit=limit, status=status, due_date_before=due_date_before, client_id=client_id, description=description, date_start=date_start, date_end=date_end)
    return incomes

# Rutas para Gastos
@app.post("/users/{user_id}/expenses/", response_model=schemas.Expense, status_code=status.HTTP_201_CREATED)
def create_expense_for_user(
    user_id: int, expense: schemas.ExpenseCreate, db: Session = Depends(get_db)
):
    return crud.create_user_expense(db=db, expense=expense, user_id=user_id)

@app.put("/users/{user_id}/expenses/{expense_id}", response_model=schemas.Expense)
def update_expense_for_user(
    user_id: int, expense_id: int, expense: schemas.ExpenseCreate, db: Session = Depends(get_db)
):
    db_expense = crud.update_expense(db, expense_id, expense)
    if db_expense is None:
        raise HTTPException(status_code=404, detail="Expense not found")
    return db_expense

@app.delete("/users/{user_id}/expenses/{expense_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_expense_for_user(user_id: int, expense_id: int, db: Session = Depends(get_db)):
    db_expense = crud.delete_expense(db, expense_id)
    if db_expense is None:
        raise HTTPException(status_code=404, detail="Expense not found")
    return {"ok": True}

@app.get("/users/{user_id}/expenses/", response_model=List[schemas.Expense])
def read_expenses_for_user(
    user_id: int,
    skip: int = 0,
    limit: int = 100,
    status: Optional[str] = None,
    due_date_before: Optional[str] = None,
    client_id: Optional[int] = None,
    description: Optional[str] = None,
    date_start: Optional[str] = None,
    date_end: Optional[str] = None,
    db: Session = Depends(get_db)
):
    expenses = crud.get_expenses(db, user_id=user_id, skip=skip, limit=limit, status=status, due_date_before=due_date_before, client_id=client_id, description=description, date_start=date_start, date_end=date_end)
    return expenses

# Rutas para Categorías
@app.post("/categories/", response_model=schemas.Category, status_code=status.HTTP_201_CREATED)
def create_category(category: schemas.CategoryCreate, db: Session = Depends(get_db)):
    db_category = crud.get_category_by_name(db, name=category.name)
    if db_category:
        raise HTTPException(status_code=400, detail="Category already registered")
    return crud.create_category(db=db, category=category)


@app.get("/categories/", response_model=List[schemas.Category])
def read_categories(skip: int = 0, limit: int = 100, db: Session = Depends(get_db)):
    categories = crud.get_categories(db, skip=skip, limit=limit)
    return categories

# Rutas para Alertas
@app.post("/users/{user_id}/alerts/", response_model=schemas.Alert, status_code=status.HTTP_201_CREATED)
def create_alert_for_user(
    user_id: int, alert: schemas.AlertCreate, db: Session = Depends(get_db)
):
    return crud.create_user_alert(db=db, alert=alert, user_id=user_id)

@app.get("/users/{user_id}/alerts/", response_model=List[schemas.AlertCreate])
def read_alerts_for_user(
    user_id: int,
    skip: int = 0,
    limit: int = 100,
    is_read: Optional[bool] = None,
    client_id: Optional[int] = None,
    due_date_before: Optional[date] = None,
    db: Session = Depends(get_db)
):
    alerts = crud.get_alerts(db, user_id=user_id, skip=skip, limit=limit)
    return alerts

@app.get("/alerts/{alert_id}", response_model=schemas.Alert)
def read_alert(
    alert_id: int, db: Session = Depends(get_db)
):
    alert = crud.get_alert(db, alert_id)
    if alert is None:
        raise HTTPException(status_code=404, detail="Alert not found")
    return alert

@app.put("/alerts/{alert_id}", response_model=schemas.Alert)
def update_alert(
    alert_id: int, alert: schemas.AlertCreate, db: Session = Depends(get_db)
):
    db_alert = crud.update_alert(db, alert_id, alert)
    if db_alert is None:
        raise HTTPException(status_code=404, detail="Alert not found")
    return db_alert

@app.delete("/alerts/{alert_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_alert(
    alert_id: int, db: Session = Depends(get_db)
):
    db_alert = crud.delete_alert(db, alert_id)
    if db_alert is None:
        raise HTTPException(status_code=404, detail="Alert not found")
    return {"ok": True}

@app.get("/alerts", response_model=List[schemas.AlertCreate])
def read_alerts(
    user_id: int,
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db)
):
    alerts = crud.get_alerts(db, user_id=user_id, skip=skip, limit=limit)
    return alerts

# Rutas para Configuraciones de Alerta
@app.post("/users/{user_id}/alert_configurations/", response_model=schemas.AlertConfiguration, status_code=status.HTTP_201_CREATED)
def create_alert_configuration_for_user(
    user_id: int, config: schemas.AlertConfigurationCreate, db: Session = Depends(get_db)
):
    return crud.create_alert_configuration(db=db, config=config, user_id=user_id)

@app.get("/users/{user_id}/alert_configurations/", response_model=List[schemas.AlertConfiguration])
def read_alert_configurations_for_user(
    user_id: int,
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db)
):
    configs = crud.get_alert_configurations(db, user_id=user_id, skip=skip, limit=limit)
    return configs

@app.get("/alert_configurations/{config_id}", response_model=schemas.AlertConfiguration)
def read_alert_configuration(
    config_id: int, db: Session = Depends(get_db)
):
    config = crud.get_alert_configuration(db, config_id)
    if config is None:
        raise HTTPException(status_code=404, detail="Alert Configuration not found")
    return config

@app.put("/alert_configurations/{config_id}", response_model=schemas.AlertConfiguration)
def update_alert_configuration(
    config_id: int, config: schemas.AlertConfigurationCreate, db: Session = Depends(get_db)
):
    db_config = crud.update_alert_configuration(db, config_id, config)
    if db_config is None:
        raise HTTPException(status_code=404, detail="Alert Configuration not found")
    return db_config

@app.delete("/alert_configurations/{config_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_alert_configuration(
    config_id: int, db: Session = Depends(get_db)
):
    db_config = crud.delete_alert_configuration(db, config_id)
    if db_config is None:
        raise HTTPException(status_code=404, detail="Alert Configuration not found")
    return {"ok": True}

# Rutas para Pipelines
@app.post("/users/{user_id}/pipelines/", response_model=schemas.Pipeline, status_code=status.HTTP_201_CREATED)
def create_pipeline_for_user(
    user_id: int, pipeline: schemas.PipelineCreate, db: Session = Depends(get_db)
):
    return crud.create_pipeline(db=db, pipeline=pipeline, user_id=user_id)

@app.get("/pipelines/{pipeline_id}", response_model=schemas.Pipeline)
def read_pipeline(
    pipeline_id: int, db: Session = Depends(get_db)
):
    pipeline = crud.get_pipeline(db, pipeline_id)
    if pipeline is None:
        raise HTTPException(status_code=404, detail="Pipeline not found")
    return pipeline

@app.get("/users/{user_id}/pipelines/", response_model=List[schemas.Pipeline])
def read_pipelines_for_user(
    user_id: int,
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db)
):
    pipelines = crud.get_pipelines(db, user_id=user_id, skip=skip, limit=limit)
    return pipelines

@app.put("/pipelines/{pipeline_id}", response_model=schemas.Pipeline)
def update_pipeline(
    pipeline_id: int, pipeline: schemas.PipelineCreate, db: Session = Depends(get_db)
):
    db_pipeline = crud.update_pipeline(db, pipeline_id, pipeline)
    if db_pipeline is None:
        raise HTTPException(status_code=404, detail="Pipeline not found")
    return db_pipeline

@app.delete("/pipelines/{pipeline_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_pipeline(
    pipeline_id: int, db: Session = Depends(get_db)
):
    db_pipeline = crud.delete_pipeline(db, pipeline_id)
    if db_pipeline is None:
        raise HTTPException(status_code=404, detail="Pipeline not found")
    return {"ok": True}

# Rutas para Stages
@app.post("/pipelines/{pipeline_id}/stages/", response_model=schemas.Stage, status_code=status.HTTP_201_CREATED)
def create_stage_for_pipeline(
    pipeline_id: int, stage: schemas.StageCreate, db: Session = Depends(get_db)
):
    return crud.create_stage(db=db, stage=stage, pipeline_id=pipeline_id)

@app.get("/stages/{stage_id}", response_model=schemas.Stage)
def read_stage(
    stage_id: int, db: Session = Depends(get_db)
):
    stage = crud.get_stage(db, stage_id)
    if stage is None:
        raise HTTPException(status_code=404, detail="Stage not found")
    return stage

@app.get("/pipelines/{pipeline_id}/stages/", response_model=List[schemas.Stage])
def read_stages_for_pipeline(
    pipeline_id: int,
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db)
):
    stages = crud.get_stages_by_pipeline(db, pipeline_id=pipeline_id, skip=skip, limit=limit)
    return stages

@app.put("/stages/{stage_id}", response_model=schemas.Stage)
def update_stage(
    stage_id: int, stage: schemas.StageCreate, db: Session = Depends(get_db)
):
    db_stage = crud.update_stage(db, stage_id, stage)
    if db_stage is None:
        raise HTTPException(status_code=404, detail="Stage not found")
    return db_stage

@app.delete("/stages/{stage_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_stage(
    stage_id: int, db: Session = Depends(get_db)
):
    db_stage = crud.delete_stage(db, stage_id)
    if db_stage is None:
        raise HTTPException(status_code=404, detail="Stage not found")
    return {"ok": True}