# ai-neuralflux foundation catalog

This root contains one commented demo file per reusable module. In its checked-in
default state it manages zero resources. The backend, provider, version pins,
and project/region locals remain active so uncommented module blocks are ready
to plan.

To try a module:

1. Uncomment `project-services.tf` and any dependencies named at the top of the
   desired module file.
2. Uncomment the desired module block and adjust its demo values.
3. Open a pull request and review both automatic Terraform plans.
4. Merge after checks pass.
5. Manually run **Terraform apply or destroy**, selecting `foundation`,
   `apply`, and typing `apply foundation`.
6. When finished, run the same workflow with `destroy` and type
   `destroy foundation`.

Everything uncommented in this root shares one state and is destroyed together.
For long-lived or independently owned applications, create a separate live root
and GCS prefix instead of adding it here.
