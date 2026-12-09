 # Regex para sustituir comillas tipográficas y rectas con comillas latinas

Testeado en LibreOffice Writer: 

Buscar:
“([^”]*)”  (comillas tipográficas)
"([^"]*)" (comillas rectas)

Reemplazar: 
replace with: «$1»

Notas: 
Las comillas rectas " delimitan el inicio y el fin de cada frase entrecomillada.
[^"]* significa "cualquier cantidad de caracteres que no sean comillas". Así capta la frase completa hasta la siguiente comilla.
Los paréntesis (...) crean un grupo de captura y $1 en el reemplazo inserta ese contenido de vuelta, ahora dentro de las comillas latinas.
