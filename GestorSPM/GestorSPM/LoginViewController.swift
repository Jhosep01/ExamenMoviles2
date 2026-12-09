import UIKit

class LoginViewController: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var usuarioTextField: UITextField!
    @IBOutlet weak var contrasenaTextField: UITextField!
    @IBOutlet weak var ingresarButton: UIButton!
    @IBOutlet weak var cerrarSesionButton: UIButton!

    private let kUsuario = "kUsuario"

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Login"
        usuarioTextField.delegate = self
        contrasenaTextField.delegate = self
        ingresarButton.layer.cornerRadius = 10
        cerrarSesionButton.layer.cornerRadius = 10

        let tap = UITapGestureRecognizer(target: self, action: #selector(ocultarTeclado))
        view.addGestureRecognizer(tap)

        cargarUsuarioGuardado()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        cargarUsuarioGuardado()
    }

    private func cargarUsuarioGuardado() {
        if let usuario = UserDefaults.standard.string(forKey: "kUsuario") {
            usuarioTextField.text = usuario
        }
    }

    @objc private func ocultarTeclado() {
        view.endEditing(true)
    }

    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        if textField == usuarioTextField {
            contrasenaTextField.becomeFirstResponder()
        } else {
            textField.resignFirstResponder()
        }
        return true
    }

    @IBAction func ingresarTapped(_ sender: UIButton) {
        view.endEditing(true)
        let usuario = (usuarioTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        let contrasena = (contrasenaTextField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)

        if usuario.isEmpty || contrasena.isEmpty {
            mostrarError("Complete el usuario y la contraseña.")
            return
        }

        if usuario.count <= 6 {
            mostrarError("El usuario debe tener más de 6 caracteres.")
            return
        }

        if contrasena.count <= 3 {
            mostrarError("La contraseña debe tener más de 3 caracteres.")
            return
        }

        UserDefaults.standard.set(usuario, forKey: kUsuario)

        guard let tareasVC = storyboard?.instantiateViewController(withIdentifier: "TareasViewController") as? ViewController else {
            return
        }
        navigationController?.pushViewController(tareasVC, animated: true)
    }

    @IBAction func cerrarSesionTapped(_ sender: UIButton) {
        view.endEditing(true)
        UserDefaults.standard.removeObject(forKey: kUsuario)
        usuarioTextField.text = ""
        contrasenaTextField.text = ""

        let alerta = UIAlertController(title: "Sesión cerrada", message: "Se eliminó el usuario guardado.", preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }

    private func mostrarError(_ mensaje: String) {
        let alerta = UIAlertController(title: "Error al iniciar sesión", message: mensaje, preferredStyle: .alert)
        alerta.addAction(UIAlertAction(title: "Aceptar", style: .default))
        present(alerta, animated: true)
    }
}
