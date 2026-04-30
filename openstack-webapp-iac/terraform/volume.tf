resource "openstack_blockstorage_volume_v3" "nfs_data" {
  count = var.create_nfs_volume ? 1 : 0
  name  = "${var.instance_name_prefix}-nfs-data"
  size  = var.nfs_volume_size_gb
}

resource "openstack_compute_volume_attach_v2" "nfs_data_attach" {
  count       = var.create_nfs_volume ? 1 : 0
  instance_id = openstack_compute_instance_v2.nfs.id
  volume_id   = openstack_blockstorage_volume_v3.nfs_data[0].id
}