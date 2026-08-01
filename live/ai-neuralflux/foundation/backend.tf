terraform {
  backend "gcs" {
    bucket = "ai-neuralflux-tf-state"
    prefix = "ai-neuralflux/foundation"
  }
}
