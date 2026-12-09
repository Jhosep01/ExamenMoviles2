import UIKit
import CoreData
import TaskPersistence

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet weak var tableView: UITableView!

    private var tareas: [NSManagedObject] = []

    private var contexto: NSManagedObjectContext {
        return (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tareas"
        tableView.dataSource = self
        tableView.delegate = self
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        recargar()
    }

    func recargar() {
        do {
            tareas = try TaskCRUD.read(in: contexto)
            tableView.reloadData()
        } catch {
            print("Error al leer tareas: \(error.localizedDescription)")
        }
    }

    @IBAction func agregar(_ sender: UIBarButtonItem) {
        let alerta = UIAlertController(title: "Nueva Tarea", message: "Ingrese el nombre de la tarea", preferredStyle: .alert)
        alerta.addTextField { textField in
            textField.placeholder = "Nombre de la tarea"
        }

        let guardar = UIAlertAction(title: "Guardar", style: .default) { [weak self] _ in
            guard let self = self,
                  let texto = alerta.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !texto.isEmpty else {
                return
            }
            do {
                try TaskCRUD.create(name: texto, in: self.contexto)
                self.recargar()
            } catch {
                print("Error al crear tarea: \(error.localizedDescription)")
            }
        }

        alerta.addAction(guardar)
        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        present(alerta, animated: true)
    }

    // MARK: - UITableViewDataSource

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return tareas.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TaskCell", for: indexPath)
        let tarea = tareas[indexPath.row]
        cell.textLabel?.text = tarea.value(forKey: "name") as? String ?? ""
        return cell
    }

    // MARK: - UITableViewDelegate

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let tarea = tareas[indexPath.row]
        let nombreActual = tarea.value(forKey: "name") as? String ?? ""

        let alerta = UIAlertController(title: "Editar Tarea", message: "Modifique el nombre de la tarea", preferredStyle: .alert)
        alerta.addTextField { textField in
            textField.text = nombreActual
        }

        let actualizar = UIAlertAction(title: "Actualizar", style: .default) { [weak self] _ in
            guard let self = self,
                  let nuevoTexto = alerta.textFields?.first?.text?.trimmingCharacters(in: .whitespacesAndNewlines),
                  !nuevoTexto.isEmpty else {
                return
            }
            do {
                try TaskCRUD.update(task: tarea, newName: nuevoTexto, in: self.contexto)
                self.recargar()
            } catch {
                print("Error al actualizar tarea: \(error.localizedDescription)")
            }
        }

        alerta.addAction(actualizar)
        alerta.addAction(UIAlertAction(title: "Cancelar", style: .cancel))
        present(alerta, animated: true)
    }

    func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            let tarea = tareas[indexPath.row]
            do {
                try TaskCRUD.delete(task: tarea, in: contexto)
                recargar()
            } catch {
                print("Error al eliminar tarea: \(error.localizedDescription)")
            }
        }
    }
}
