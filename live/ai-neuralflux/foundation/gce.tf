# Small private demo VM. It has no external IP and accepts SSH only through IAP.
module "gce" {
  source = "../../../modules/gce"

  project_id = local.project_id
  instances = {
    demo-gce-vm = {
      zone                  = "us-east1-b"
      machine_type          = "e2-micro"
      subnetwork            = module.vpc.subnets["demo-gce-us-east1"].self_link
      service_account_email = module.runtime_iam.service_accounts["demo-gce"].email
      boot_image            = "projects/debian-cloud/global/images/family/debian-12"
      tags                  = ["iap-ssh"]
      deletion_protection   = false
    }
  }

  depends_on = [module.services]
}
