# ============================================
# Сеть
# ============================================
resource "yandex_vpc_network" "network" {
  name = "ipiris10-network"
}

# ============================================
# Подсеть
# ============================================
resource "yandex_vpc_subnet" "subnet" {
  name           = "ipiris10-subnet"
  zone           = "ru-central1-d"
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = ["192.168.10.0/24"]
}

# ============================================
# Образ Container Optimized Image
# ============================================
data "yandex_compute_image" "coi" {
  family    = "container-optimized-image"
  folder_id = "standard-images"
}

# ============================================
# Виртуальная машина
# ============================================
resource "yandex_compute_instance" "vm" {
  name        = "ipiris10-docker-engine"
  hostname    = "ipiris10-docker-engine"
  zone        = "ru-central1-d"
  platform_id = "standard-v3"

  resources {
    cores         = 2
    core_fraction = 20
    memory        = 8
  }

  scheduling_policy {
    preemptible = true
  }

  boot_disk {
    initialize_params {
      name     = "ipiris10-docker-engine-boot-disk"
      image_id = data.yandex_compute_image.coi.id
      type     = "network-ssd"
      size     = 25
    }
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.subnet.id
    nat       = true
  }

  metadata = {
    ssh-keys = "yc-user:${file("~/.ssh/ipiris10-docker-engine.pub")}"

    docker-compose = yamlencode({
      version = "3.7"
      services = {
        db = {
          image = "postgres:15"
          environment = {
            POSTGRES_USER     = "root"
            POSTGRES_PASSWORD = "root"
            POSTGRES_DB       = "bookstore"
          }
          restart = "always"
        }
        app = {
          image = "jmix/jmix-bookstore"
          environment = {
            MAIN_DATASOURCE_URL = "jdbc:postgresql://db/bookstore"
          }
          ports      = ["8080:8080"]
          depends_on = ["db"]
          restart    = "always"
        }
      }
    })
  }

  # Игнорируем изменения boot_disk при выходе нового образа в семействе
  lifecycle {
    ignore_changes = [
      boot_disk[0].initialize_params[0].image_id
    ]
  }
}
