import mysql.connector
from getpass import getpass
connection = None



def connect_to_database():
    global connection
    if connection is None:
        try:
            connection = mysql.connector.connect(
                host="localhost", user ="root", password="1234", database="Aprendizaje_en_Linea"
            )
        except mysql.connector.Error as err:
            print(f"Error: {err}")

def disconnect_from_database():
    global connection
    if connection is not None:
        connection.close()
        connection = None
    


def obtener_estudiantes_curso(curso_id):
    try:
        mycursor = connection.cursor()
        mycursor.callproc('ObtenerEstudiantesCurso', [curso_id])
        resultados = mycursor.stored_results()  #es un tipo iterable donde estan los resultados del select, devolviendo registros 
        resultados = list(resultados)
        resultados = resultados[0].fetchall() #para sacar los datos 
        return resultados
    except Exception as e:
        print("Error para obtener estudiantes",e)


def agregar_usuario():
    try:
        nombre = input("Agrega un nuevo usuario: ")
        apellidos = input("Agrega un nuevo apellidos: ")
        nombre_usuario = input("Añadir un NICK: ")
        correo_electronico = input("Agrega un nuevo correo Electronico: ")
        password = getpass("Agrega un nuevo password: ")
        ciudad = input("Agrega un nuevo ciudad: ")
        rol = input("Agrega un nuevo rol: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("Registrar", [nombre, apellidos, nombre, correo_electronico, 
                                        password, ciudad, rol, None])
        connection.commit()
        print("Resultado: ", resultado[7]) #si quiero saber el ultimo agregado puedo poner un print(resuldado[-1])  
    except Exception as e: 
        print("Error", e)

def login_usuario():
    try:
        usuario = input("Agregar el usuario: ")
        password = getpass("Agrega la contraseña: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("LoginUsuario", [usuario, password, None])
        if resultado[2] == 0:
            print("Login correcto.")
            print("Estas son tus clases...")
        else:
            print("Login incorrecto.")
    except Exception as e:
        print("Error el usuario no a sido agragado.", e)

def crear_curso():
    try:
        nombre = input("Nombre curso: ")
        descripcion = input("Descripcion del curso: ")
        instructor = input("El profesor es: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("CrearCurso", [nombre, descripcion, instructor, None])
        connection.commit()
        if resultado[3] == 0:
            print("OK")
        else:
            print("El curso no esta creado.")
    except Exception as e:
        print("Error al crear curso.", e)

def inscribir_usuario_en_curso():
    try:
        usuario = input("Ingresa el usuario: ")
        curso = input("Ingresa el curso: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("InscribirUsuarioEnCurso", [usuario, curso, None])
        connection.commit()
        if resultado[2] == 0:
            print("Usuario inscrito exitosamente.")
        else:
            print("ERROR.", resultado[2])
    except Exception as e:
        print("Error al inscribir usuario.", e)

def actualizar_calificacion():
    try:
        usuario = input("Ingrese usuario: ")  
        curso = input("Ingrese el curso: ")
        calificacion = input("Añadir calificacion: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("ActualizarCalificacion", [usuario, curso, calificacion, None])
        connection.commit()
        if resultado[3] == 0:
            print("Calificacion actualizada.")
        else:
            print("Error", resultado[3])
    except Exception as e:
        print("La calificacion no ha sido agregada.", e)

def completar_curso():
    try:
        usuario = input("Ingrese el usuario: ")
        curso = input("Ingrese el curso: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("CompletarCurso", [usuario, curso, None])
        connection.commit()
        if resultado[2] == 0:
            print("Curso completado.")
        else:
            print("Error", resultado[2])
    except Exception as e:
        print("El curso no se a completado.", e)

def generar_certificado():
    try:
        usuario = input("Ingrese el usuario: ")
        curso = input("Ingrese el curso: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("GenerarCertificado", [usuario, curso, None])
        connection.commit()
        if resultado[2] == 0:
            print("Cerfificado obtenido.")
        else:
            print("Error.", resultado[2])
    except Exception as e:
        print("NO obtiene certificado...", e)

def añadir_modulo():
    try:
        curso = input("Ingrese el curso: ")
        modulo = input("Ingrese el modulo: ")
        descripcion = input("Ingrese la descripcion: ")
        orden = input("Ingrese el orden: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("AñadirModulo", [curso, modulo, descripcion, orden, None])
        connection.commit()
        if resultado[4] == 0:
            print("Modulo agregado.")
        else:
            print("Error.", resultado[4])
    except Exception as e:
        print("No se a agregado el modulo.", e)

def añadir_leccion():
    try:
        modulo = input("Ingrese el modulo: ")
        nombre = input("Ingrese el nombre de la leccion: ")
        contenido = input("Ingrese el contenido de la leccion: ")
        tipo = input("Ingrese el tipo de leccion: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("AñadirLeccion", [modulo, nombre, contenido, tipo, None])
        connection.commit()
        if resultado[4] == 0:
            print("Leccion añadida.")
        else:
            print("Error.", resultado[4])
    except Exception as e:
        print("No se a agregado la leccion.", e)

def cambiar_estado_usuario():
    try:
        usuario = input("Ingrese el usuario: ")
        nuevo_estado = input("Ingrese el nuevo estado: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("CambiarEstadoUsuario", [usuario, nuevo_estado, None])
        connection.commit()
        if resultado[2] == 0:
            print("Estado del usuario cambiado.")
        else:
            print("Error.", resultado[2])
    except Exception as e:
        print("No se a cambiado el estado del usuario.", e)

def obtener_progreso_curso():
    try:
        usuario = input("Ingrese el numero del alumno: ")
        curso = input("Ingrese el curso del alumno: ")
        mycursor = connection.cursor()
        mycursor.callproc("ObtenerProgresoCurso", [usuario, curso])
        resultados = mycursor.stored_results()
        resultados = list(resultados)
        resultados = resultados[0].fetchall()
        return resultados
    except Exception as e:
        print("Error para obtener progreso",e)

def obtener_lista_de_examenes():
    try: 
        curso = input("Ingrese el curso: ")
        mycursor = connection.cursor()
        mycursor.callproc("ObtenerExamenesCurso", [curso])
        resultados = mycursor.stored_results()
        resultados = list(resultados)
        resultados = resultados[0].fetchall()
        return resultados
    except Exception as e:
        print("Error para obtener examenes",e)

def registrar_venta():
    try:
        codigo = input("Ingrese el codigo de venta: ")
        descuento = input("Ingrase el descuento: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("RegistrarVenta", [codigo, descuento, None])
        connection.commit()
        if resultado[2] == 0:
            print("Venta aceptada.")
        else:
            print("Error en la venta.")
    except Exception as e:
        print("Error de registro.")

def obtener_estadisticas_curso():
    try:
        curso = input("Ingrese el curso: ")
        mycursor = connection.cursor()
        mycursor.callproc("ObtenerEstadisticasCurso", [curso])
        resultados = mycursor.stored_results()
        resultados = list(resultados)
        resultados = resultados[0].fetchall()
        return resultados
    except Exception as e:
        print("Error para obtener estadisticas",e)
    
def eliminar_usuario():
    try:
        usuario_id = input("Ingrese el ID del usuario a eliminar: ")
        mycursor = connection.cursor()
        resultado = mycursor.callproc("EliminarUsuario", [usuario_id, None])
        connection.commit()
        if resultado[1] == 0:
            print("Usuario eliminado exitosamente.")
        else:
            print("Error al eliminar usuario.", resultado[1])
    except Exception as e:
        print("Error al eliminar usuario.", e)
        
