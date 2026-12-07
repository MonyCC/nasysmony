from fastapi import FastAPI

app = FastAPI()


@app.get("/")
def read_root():
    return {"message": "Hello my name is Song Sodamony ID: e20220556"}


@app.get("/")
def read_item(name: str, age: int):
    return {"name": name, "age": age}