import os
from azure.servicebus import ServiceBusClient, ServiceBusMessage

class AzureQueue:
    def __init__(self, logger):
        self.logger = logger
        self.conn_str = os.environ.get("AZURE_SERVICEBUS_CONNECTION")
        if not self.conn_str:
            raise ValueError("AZURE_SERVICEBUS_CONNECTION not set")
        self.client = ServiceBusClient.from_connection_string(self.conn_str)

    def get_queue_sender(self, queue_name):
        return self.client.get_queue_sender(queue_name)

    def send_message(self, queue_name, message_body, message_attributes=None):
        try:
            with self.client.get_queue_sender(queue_name) as sender:
                msg = ServiceBusMessage(message_body)
                sender.send_messages(msg)
            self.logger.info(f"Message Sent to Azure queue: {queue_name}")
            return True
        except Exception as e:
            self.logger.exception("Failed to send message to Azure queue")
            raise
