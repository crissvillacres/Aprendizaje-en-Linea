import bdd

bdd.connect_to_database()



print("Aprendizaje en Linea\n" 
"Usuarios\n" 
"Cursos")
opcion = "-1"

while opcion != "0":
    opcion = input("Seleccione una opcion: \n" 
    "1. Ver cursos: \n" 
    "2. Ver Usuarios: \n"
    "3. Agregar Usuario: \n"
    "4. Login Usuario: \n"
    "5. Crear curso: \n"
    "6. Incribir curso: \n"
    "7. Actualizar calificacion: \n"
    "8. Completar curso: \n"
    "9. Obtener certificado: \n"
    "10. Añadir modulo: \n"
    "11. Añadir leccion: \n"
    "12. Cambiar estado usuario: \n"
    "13. Obtener progreso de curso: \n"
    "14. Lista de examenes: \n"
    "15. Registrar venta: \n"
    "16. Obtener estadisticas de curso: \n"
    "17. Eliminar usuario...\n")


    if(opcion == "1"):
        print("Mostrando cursos...")
    elif(opcion == "2"):
        print("Mostrando usuarios...")
        curso = input("Indique el curso que quiere consultar: ")
        alumnos = bdd.obtener_estudiantes_curso(curso)
        for alumno in alumnos:
            print(alumno)
    elif(opcion == "3"):
        print("Agregar usuario...")
        bdd.agregar_usuario()
    elif(opcion == "4"):
        print("Login Usuario...")
        bdd.login_usuario()
    elif(opcion == "5"):
        print("Crear Curso...")
        bdd.crear_curso()
    elif(opcion == "6"):
        print("Incribir usuario...")
        bdd.inscribir_usuario_en_curso()
    elif(opcion == "7"):
        print("Calificaciones...")
        bdd.actualizar_calificacion()
    elif(opcion == "8"):
        print("Completar curso...")
        bdd.completar_curso()
    elif(opcion == "9"):
        print("Certificado...")
        bdd.generar_certificado()
    elif(opcion == "10"):
        print("Modulos...")
        bdd.añadir_modulo()
    elif(opcion == "11"):
        print("Lecciones...")
        bdd.añadir_leccion()
    elif(opcion == "12"):
        print("Cambiar estado usuario...")
        bdd.cambiar_estado_usuario()
    elif(opcion == "13"):
        print("Obtener progreso del curso...")
        registros = bdd.obtener_progreso_curso()
        print(registros)
    elif(opcion == "14"):
        print("Obtener lista de examenes...")
        registros = bdd.obtener_lista_de_examenes()
        print(registros)
    elif(opcion == "15"):
        print("Venta...")
        bdd.registrar_venta()
    elif(opcion == "16"):
        print("Obtener estadisticas de curso..")
        registros = bdd.obtener_estadisticas_curso()
        print(registros)
    elif(opcion == "17"):
        print("Eliminar usuario...")
        bdd.eliminar_usuario()
    elif(opcion == "0"):
        print("Saliendo...")
    

   
bdd.disconnect_from_database()




