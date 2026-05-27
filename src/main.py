import functions_framework

@functions_framework.http
def hello_http(request):
    return {"msg": "hello from interna CRF"}, 200