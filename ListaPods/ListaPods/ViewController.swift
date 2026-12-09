import UIKit
import Alamofire
import AlamofireImage

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    @IBOutlet weak var tableView: UITableView!

    private var lista: [ItemModel] = []
    private let mockURL = "https://raw.githubusercontent.com/Jhosep01/ExamenMoviles2/main/ListaPods/ListaPods/mock.json"

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "ListaPods"
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 150
        cargarDatos()
    }

    private func cargarDatos() {
        AF.request(mockURL).validate().responseDecodable(of: [ItemModel].self) { [weak self] response in
            guard let self = self else { return }
            switch response.result {
            case .success(let items):
                self.lista = items
                self.tableView.reloadData()
            case .failure:
                self.cargarMockLocal()
            }
        }
    }

    private func cargarMockLocal() {
        guard let url = Bundle.main.url(forResource: "mock", withExtension: "json") else {
            return
        }
        AF.request(url).responseDecodable(of: [ItemModel].self) { [weak self] response in
            guard let self = self else { return }
            if case .success(let items) = response.result {
                self.lista = items
                self.tableView.reloadData()
            } else if let data = try? Data(contentsOf: url),
                      let items = try? JSONDecoder().decode([ItemModel].self, from: data) {
                self.lista = items
                self.tableView.reloadData()
            }
        }
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return lista.count
    }

    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 150
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "MyTableViewCell", for: indexPath) as? MyTableViewCell else {
            return UITableViewCell()
        }
        let item = lista[indexPath.row]
        cell.myLabel.text = item.nombre
        if let url = URL(string: item.image) {
            cell.myImage.af.setImage(withURL: url)
        }
        return cell
    }
}
