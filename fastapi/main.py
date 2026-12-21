from db import *
from fastapi import FastAPI, Response, status
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI()

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.on_event("startup")
async def startup():
    await create_table()

@app.post("/create_user")
async def _(username, password):
    await create_user(username, password)
    return "created"


@app.post("/read_user")
async def _():
    result = await read_user()
    return result


@app.post("/update_user")
async def _(id: int, username: str, password: str):
    await update_user(id, username, password)
    return "updated"


@app.post("/delete_user")
async def _(id: int):
    await delete_user(id)
    return "deleted"

@app.post("/sign_up")
async def _(username,password):
    result = await sign_up(username,password)

    if result == True:
        return Response(status_code=status.HTTP_201_CREATED)
    else:
        return Response(status_code=status.HTTP_409_CONFLICT)

@app.post("/sign_in")
async def _(username,password):
    result = await sign_in(username,password)

    if result == True:
        return Response(status_code=status.HTTP_202_ACCEPTED)
    else:
        return Response(status_code=status.HTTP_401_UNAUTHORIZED)
