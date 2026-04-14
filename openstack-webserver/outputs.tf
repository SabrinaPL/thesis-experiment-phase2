output "instance_name" {
  value = openstack_compute_instance_v2.web.name
}

output "instance_id" {
  value = openstack_compute_instance_v2.web.id
}

output "floating_ip" {
  value = openstack_networking_floatingip_v2.web.address
}

output "ansible_inventory_file" {
  value = local_file.ansible_inventory.filename
}

output "generated_web_content_file" {
  value = local_file.web_content.filename
}
